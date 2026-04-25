import { Injectable } from '@nestjs/common';
import { lastValueFrom } from 'rxjs';
import { HttpService } from '@nestjs/axios';
import { AmqpConnection } from '@golevelup/nestjs-rabbitmq';

import { AppConfigService } from '@/common/services/app-config.service';
import { FileService } from '@/common/services/s3.service';
import { RabbitExchanges } from '@/common';

import type { User } from '../user/models/user.model';
import type { Item } from '../item/models/item.model';
import { RmqItemRequests } from '../item/enums/rmqs.enum';

import type { IFindOptions } from './repository/inspiration.repository';
import { InspirationRepository } from './repository/inspiration.repository';
import type { CreateInspirationDto } from './dtos/create.inspiration.dto';
import type { Inspiration } from './models/inspiration.model';

@Injectable()
export class InspirationService {
    constructor(
        private readonly repository: InspirationRepository,
        private readonly http: HttpService,
        private readonly config: AppConfigService,
        private readonly fileService: FileService,
        private readonly amqp: AmqpConnection,
    ) {}

    async getInspirationFromAi(user: User): Promise<string[]> {
        const items = await this.amqp.request<Item[]>({
            exchange: RabbitExchanges.REQUESTS,
            routingKey: RmqItemRequests.GetAll,
            payload: { user },
        });
        const aiApiUrl = this.config.aiApiConfig.inspirationUrl;
        const userAge = user.birthDate ? this.calculateAge(user.birthDate) : 33;

        const data = {
            items,
            sex: user.gender || 'man',
            age: userAge,
            ['body_type']: [user.bodyShape || []],
            ['eyes_color_type']: [user.eyeColor || []],
            ['skin_tone_type']: [user.skinColor || []],
            ['hair_color_type']: [user.hairColor || []],
            ['clothing_style_preferred']: user.styles.map((i) => i.name),
            ['substyle']: user.occasions.map((i) => i.name),
            ['fav_colors']: user.colors.map((i) => i.name),
            ['fav_patterns']: user.patterns.map((i) => i.name),
            ['number_of_images']: 50,
        };
        const response = await lastValueFrom(this.http.post(aiApiUrl, data));
        const inspiration = response.data.message.map((insp) => ({
            // eslint-disable-next-line unicorn/no-null
            id: null,
            image: insp,
        }));

        // prev version
        // const savedInspiration =
        //     await this.repository.findForGetInspirationFromAi(user);

        // return [...inspiration, ...savedInspiration];

        return [...inspiration];
    }

    async getInspirationInputFromAi(user: User, payload): Promise<string[]> {
        const aiApiUrl = this.config.aiApiConfig.inspirationUrl;
        const aiApiUrlSearch = `${aiApiUrl}/search`;

        const userAge = user.birthDate ? this.calculateAge(user.birthDate) : 33;

        const data = {
            search_query: payload.query,
            sex: user.gender || 'man',
            age: userAge,
            number_of_images: 30,
        };
        const response = await lastValueFrom(
            this.http.post(aiApiUrlSearch, data),
        );

        const inspiration = response.data.message.urls.map((insp) => ({
            // eslint-disable-next-line unicorn/no-null
            id: null,
            image: insp,
        }));

        return [...inspiration];
    }

    async create(
        options: CreateInspirationDto,
        user: User,
    ): Promise<Inspiration> {
        const imageBuffer = await this.fileService.downloadImageFromUrl(
            options.image,
        );
        const imageUrl = await this.fileService.uploadImage(
            imageBuffer,
            'outfit_checks',
            user.id,
        );

        options.image = imageUrl;

        return this.repository.create(options, user);
    }

    async findPaginated(filter: IFindOptions<Inspiration>, user: User) {
        return this.repository.findPaginated(filter, user);
    }

    async findOne(id: number, user: User): Promise<Inspiration> {
        return this.repository.findOne({
            where: { id, user: { id: user.id } },
        });
    }

    async remove(id: number, user: User): Promise<void> {
        await this.repository.delete(id, user);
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
}
