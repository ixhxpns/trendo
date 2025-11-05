import {
    BadRequestException,
    Injectable,
    NotFoundException,
} from '@nestjs/common';
import { AmqpConnection } from '@golevelup/nestjs-rabbitmq';
import { lastValueFrom } from 'rxjs';
import { HttpService } from '@nestjs/axios';
import { InjectRepository } from '@nestjs/typeorm';
import { Repository } from 'typeorm';

import { RabbitExchanges } from '@/common';
import { AppConfigService } from '@/common/services/app-config.service';
import { FileService } from '@/common/services/s3.service';

import { User } from '../user/models/user.model';
import type { Item } from '../item/models/item.model';
import type { Occasion } from '../occasion/models/occasion.model';
import { RmqOccasionRequests } from '../occasion/enums/rmqs.enum';

import type { CreateOutfitCheckDto } from './dtos/create.outfit-check.dto';
import type { RecommendationDto } from './dtos/recommendation.dto';
import type { IFindOptions } from './repository/outfit-check.repository';
import { OutfitCheckRepository } from './repository/outfit-check.repository';
import type { OutfitCheck } from './models/outfit-check.model';

@Injectable()
export class OutfitCheckService {
    constructor(
        private readonly repository: OutfitCheckRepository,
        private readonly http: HttpService,
        private readonly amqp: AmqpConnection,
        private readonly config: AppConfigService,
        private readonly fileService: FileService,

        @InjectRepository(User)
        private readonly userRepository: Repository<User>,
    ) {}

    async getRecommendation(
        id: number,
        user: User,
        file: Express.Multer.File,
        body: RecommendationDto,
    ) {
        const occasion = await this.amqp.request<Occasion>({
            exchange: RabbitExchanges.REQUESTS,
            routingKey: RmqOccasionRequests.GetOneById,
            payload: { id },
        });

        if (!file) {
            throw new BadRequestException('Image file is required');
        }

        const url = await this.fileService.uploadImage(
            file,
            'outfit_checks',
            user.id,
            true,
        );

        // url example for local testing 'https://v3.fal.media/files/rabbit/ZlpXPEFKFvEKn4-hBZtGW_image.jpg'
        // const url =
        //     'https://v3.fal.media/files/rabbit/ZlpXPEFKFvEKn4-hBZtGW_image.jpg';

        const res = await this.getOutfitCheckRecommendationFromAi(
            occasion,
            url,
            body,
            user,
        );

        return res;
    }

    async getNonAuthRecommendation(
        id: number,
        file: Express.Multer.File,
        body: RecommendationDto,
    ) {
        const occasion = await this.amqp.request<Occasion>({
            exchange: RabbitExchanges.REQUESTS,
            routingKey: RmqOccasionRequests.GetOneById,
            payload: { id },
        });

        if (!file) {
            throw new BadRequestException('Image file is required');
        }

        const url = await this.fileService.uploadImage(
            file,
            'outfit_checks',
            0,
            true,
        );

        const res = await this.getOutfitCheckRecommendationFromAi(
            occasion,
            url,
            body,
        );

        return res;
    }

    // eslint-disable-next-line sonarjs/cognitive-complexity
    async getOutfitCheckRecommendationFromAi(
        occasion: Occasion,
        url: string,
        payload: RecommendationDto,
        user?: User,
    ): Promise<{ items: Item[]; outfitUrl: string } | []> {
        const aiApiUrl = this.config.aiApiConfig.outfitCheckRecommendationUrl;
        const userProfilePayload = user
            ? {
                  favorite_colors: user.colors?.map((i) => i.name) ?? [],
                  preferred_clothing_styles:
                      user.styles?.map((i) => i.name) ?? [],
                  favorite_aesthetics:
                      user.aesthetics?.map((i) => i.name) ?? [],
                  preferred_patterns: user.patterns?.map((i) => i.name) ?? [],
                  lifestyle_needs: user.lifestyle,
                  cultural_considerations: user.cultural,
                  height_cm:
                      user.height && typeof user.height === 'string'
                          ? Number.parseInt(
                                user.height.replace(/\D/g, ''),
                                10,
                            ) || 180
                          : 180,
                  body_type: user.bodyShape,
                  style_personality: user.styleGoal,
              }
            : {};
        const data = {
            occasion: {
                type: occasion.name,
                specific_event: payload.specificEvent || '',
                dress_code: payload?.dressCode || '',
                duration: payload?.duration || '',
                duration_hours: payload?.durationHours || undefined,
                activities: payload?.activities || [],
            },
            url,
            weather: {
                temperature: payload?.temperature || undefined,
                feels_like: payload?.feelslike || undefined,
                conditions: payload?.conditions || undefined,
                humidity: payload?.humidity || undefined,
                wind_speed: payload?.windkph || undefined,
            },
            user_profile: userProfilePayload,
            specific_concerns: payload?.anyConcerns || '',
        };

        const response = await lastValueFrom(this.http.post(aiApiUrl, data));
        const outfitCheck = response.data.message;
        outfitCheck.image = url;
        outfitCheck.occasion = occasion;

        return outfitCheck;
    }

    async getRecommendationSymple(payload: { url: string }) {
        const aiApiUrl = this.config.aiApiConfig.outfitCheckRecommendationUrl;
        const data = {
            event: 'No specific event',
            url: payload.url,
        };
        const response = await lastValueFrom(this.http.post(aiApiUrl, data));
        const outfitCheck = response.data.message;
        outfitCheck.image = payload.url;

        return outfitCheck;
    }

    async create(
        options: CreateOutfitCheckDto,
        user: User,
    ): Promise<OutfitCheck> {
        if (options.occasionId) {
            await this.ensureUserHasOccasion(user.id, options.occasionId);
        }

        if (options.image) {
            const imageBuffer = await this.fileService.downloadImageFromUrl(
                options.image,
            );
            const imageUrl = await this.fileService.uploadImage(
                imageBuffer,
                'outfit_checks',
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

    async findPaginated(filter: IFindOptions<OutfitCheck>, user: User) {
        return this.repository.findPaginated(filter, user);
    }

    async findOne(id: number, user: User): Promise<OutfitCheck> {
        return this.repository.findOne({
            where: { id, user: { id: user.id } },
            relations: ['occasion'],
        });
    }

    async remove(id: number, user: User): Promise<void> {
        await this.repository.delete(id, user);
    }
}
