import { Injectable, NotFoundException } from '@nestjs/common';
import { AmqpConnection } from '@golevelup/nestjs-rabbitmq';
import { lastValueFrom } from 'rxjs';
import { HttpService } from '@nestjs/axios';
import { InjectRepository } from '@nestjs/typeorm';
import { Repository } from 'typeorm';
import isEqual from 'lodash/isEqual';

import { RabbitExchanges } from '@/common';
import { AppConfigService } from '@/common/services/app-config.service';
import { FileService } from '@/common/services/s3.service';

import { User } from '../user/models/user.model';
import { RmqItemRequests } from '../item/enums/rmqs.enum';
import type { Item } from '../item/models/item.model';
import type { Occasion } from '../occasion/models/occasion.model';
import { RmqOccasionRequests } from '../occasion/enums/rmqs.enum';

import type { Outfit } from './models/outfit.model';
import type { CreateOutfitDto } from './dtos/create.outfit.dto';
import type { UpdateOutfitDto } from './dtos/update.outfit.dto';
import type { IFindOptions } from './repository/outfit.repository';
import { OutfitRepository } from './repository/outfit.repository';

interface IOutfitItem {
    name: string;
    id: string;
}

interface IOutfit {
    headwear: IOutfitItem;
    top: IOutfitItem;
    outer_layer: IOutfitItem;
    bottom: IOutfitItem;
    footwear: IOutfitItem;
}
@Injectable()
export class OutfitService {
    constructor(
        private readonly repository: OutfitRepository,
        private readonly http: HttpService,
        private readonly amqp: AmqpConnection,
        private readonly config: AppConfigService,
        private readonly fileService: FileService,

        @InjectRepository(User)
        private readonly userRepository: Repository<User>,
    ) {}

    async getRecommendationForAllItems(
        id: number,
        user: User,
        options?: { photo?: string },
    ) {
        const occasion = await this.amqp.request<Occasion>({
            exchange: RabbitExchanges.REQUESTS,
            routingKey: RmqOccasionRequests.GetOneById,
            payload: { id },
        });

        const items = await this.amqp.request<Item[]>({
            exchange: RabbitExchanges.REQUESTS,
            routingKey: RmqItemRequests.GetAll,
            payload: { user },
        });

        const res = await this.getRecommendationFromAi(
            occasion,
            items,
            user,
            options?.photo,
        );

        return res;
    }

    async getRecommendationForSelectedItems(
        occasionId: number,
        itemIds: number[],
        user: User,
        options?: { photo?: string },
    ) {
        const occasion = await this.amqp.request<Occasion>({
            exchange: RabbitExchanges.REQUESTS,
            routingKey: RmqOccasionRequests.GetOneById,
            payload: { id: occasionId },
        });

        const items = await this.amqp.request<Item[]>({
            exchange: RabbitExchanges.REQUESTS,
            routingKey: RmqItemRequests.GetManyByIds,
            payload: { ids: itemIds, user },
        });

        // Only pass the found items to AI
        if (!items || items.length === 0) {
            return { items: [], outfitUrl: undefined };
        }

        const res = await this.getRecommendationFromAi(
            occasion,
            items,
            user,
            options?.photo,
        );

        return res;
    }

    async getRecommendationFromAi(
        occasion: Occasion,
        items: Item[],
        user: User,
        photo?: string,
    ): Promise<{ items: Item[]; outfitUrl: string } | []> {
        const aiApiUrl = this.config.aiApiConfig.recommendationUrl;
        const userAge = user.birthDate ? this.calculateAge(user.birthDate) : 33;

        const formattedItems = items.map((item) => ({
            ...item,
            subcategory: item.subcategory?.name ?? '',
            image: item.image ?? '',
        }));

        // get only int
        const height =
            user.height && typeof user.height === 'string'
                ? Number.parseInt(user.height.replace(/\D/g, ''), 10) || 180
                : 180;

        const data = {
            event: occasion.name,
            //TODO: Here should be 'simple' or 'advanced'based on user subscription (advanced for subscribed)
            mods_case: 'simple',
            sex: user.gender || 'man',
            height,
            age: userAge,
            items: formattedItems,
            color_of_eyes: user.eyeColor,
            color_of_hair: user.hairColor,
            skin_tone: user.skinColor,
            user_image: photo || '',
        };
        // console.log('photo', photo);
        const response = await lastValueFrom(this.http.post(aiApiUrl, data));
        const outfitJson = String(response.data.message.outfit_obj);

        const outfitItems: IOutfit = JSON.parse(outfitJson);
        // prev version v2 from AI
        // const outfitUrl = response.data.message.url_image as string;

        const outfitUrlBase64 = response.data.message.url_image as string;

        const outfitUrl = await this.fileService.uploadBase64Image(
            outfitUrlBase64,
            'outfits',
            user.id,
        );

        const ids = Object.values(outfitItems)
            .map((item) => Number.parseInt(String(item.id), 10))
            .filter((n) => !Number.isNaN(n));

        if (ids.length === 0) {
            return [];
        }

        const resItems = await this.amqp.request<Item[]>({
            exchange: RabbitExchanges.REQUESTS,
            routingKey: RmqItemRequests.GetManyByIds,
            payload: { ids, user },
        });

        return { items: resItems, outfitUrl };
    }

    private calculateAge(dataDate): number {
        // eslint-disable-next-line @typescript-eslint/no-unsafe-argument
        const birthDate = new Date(dataDate);
        const today = new Date();

        let age = today.getFullYear() - birthDate.getFullYear();
        const hasHadBirthdayThisYear =
            today.getMonth() > birthDate.getMonth() ||
            (today.getMonth() === birthDate.getMonth() &&
                today.getDate() >= birthDate.getDate());

        if (!hasHadBirthdayThisYear) {
            age--;
        }

        return age;
    }

    async create(options: CreateOutfitDto, user: User): Promise<Outfit> {
        if (options.occasionId) {
            await this.ensureUserHasOccasion(user.id, options.occasionId);
        }

        if (options.image) {
            const imageBuffer = await this.fileService.downloadImageFromUrl(
                options.image,
            );
            const imageUrl = await this.fileService.uploadImage(
                imageBuffer,
                'outfits',
                user.id,
            );

            options.image = imageUrl;
        }

        return this.repository.create(options, user);
    }

    private async ensureUserHasOccasion(
        userId: number,
        occasionId: number,
    ): Promise<void> {
        const user = await this.userRepository.findOne({
            where: { id: userId },
            relations: ['occasions'],
        });

        if (!user) {
            throw new NotFoundException('User not found');
        }

        const hasOccasion = user.occasions.some(
            (occasion) => occasion.id === occasionId,
        );

        if (!hasOccasion) {
            user.occasions.push({ id: occasionId } as Occasion);
            await this.userRepository.save(user);
        }
    }

    async update(
        id: number,
        options: CreateOutfitDto | UpdateOutfitDto,
        user: User,
    ): Promise<Outfit> {
        if (options.itemIds && !options.image) {
            const oldOutfit = await this.repository.findOneById(id, user);
            const itemIds = oldOutfit.items.map((item) => item.id);

            if (!isEqual([...options.itemIds].sort(), [...itemIds].sort())) {
                if (oldOutfit.image) {
                    await this.fileService.deleteOldImage(oldOutfit.image);
                }

                const recommendation =
                    await this.getRecommendationForSelectedItems(
                        options.occasionId ?? oldOutfit.occasion.id,
                        itemIds,
                        user,
                    );
                const newImage = Array.isArray(recommendation)
                    ? undefined
                    : recommendation.outfitUrl;

                if (newImage) {
                    const imageBuffer =
                        await this.fileService.downloadImageFromUrl(newImage);
                    const imageUrl = await this.fileService.uploadImage(
                        imageBuffer,
                        'outfits',
                        user.id,
                    );

                    options.image = imageUrl;
                }
            }
        }

        return this.repository.update(id, options, user);
    }

    async findPaginated(filter: IFindOptions<Outfit>, user: User) {
        return this.repository.findPaginated(filter, user);
    }

    async findOne(id: number, user: User): Promise<Outfit> {
        return this.repository.findOne({
            where: { id, user: { id: user.id } },
            relations: ['items', 'occasion'],
        });
    }

    async remove(id: number, user: User): Promise<void> {
        await this.repository.delete(id, user);
    }

    async getNotWearedStatistic(user: User) {
        const res = await this.repository.getNotWearedStatistic(user);

        return res;
    }
}
