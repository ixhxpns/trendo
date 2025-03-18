import { Injectable } from '@nestjs/common';
import { AmqpConnection } from '@golevelup/nestjs-rabbitmq';
import { lastValueFrom } from 'rxjs';
import { HttpService } from '@nestjs/axios';

import { RabbitExchanges } from '@/common';
import { AppConfigService } from '@/common/services/app-config.service';

import type { User } from '../user/models/user.model';
import { RmqItemRequests } from '../item/enums/rmqs.enum';
import type { Item } from '../item/models/item.model';
import type { Occasion } from '../occasion/models/occasion.model';
import { RmqOccasionRequests } from '../occasion/enums/rmqs.enum';

import type { Outfit } from './models/outfit.model';
import type { CreateOutfitDto } from './dtos/create.outfit.dto';
import type { UpdateOutfitDto } from './dtos/update.outfit.dto';
import type { IFindOptions } from './repository/outfit.repository';
import { OutfitRepository } from './repository/outfit.repository';

@Injectable()
export class OutfitService {
    constructor(
        private readonly repository: OutfitRepository,
        private readonly http: HttpService,
        private readonly amqp: AmqpConnection,
        private readonly config: AppConfigService,
    ) {}

    async getRecommendation(id: number, user: User) {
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
        const aiApiUrl = this.config.aiApiConfig.recommendationUrl;
        const data = {
            event: occasion.name,
            sex: user.gender || 'man',
            items,
        };
        const response = await lastValueFrom(this.http.post(aiApiUrl, data));

        //TODO: after update on AI backend write the code to return it as outfit entity
        return response.data;
    }

    async create(options: CreateOutfitDto, user: User): Promise<Outfit> {
        return this.repository.create(options, user);
    }

    async update(
        id: number,
        options: CreateOutfitDto | UpdateOutfitDto,
        user: User,
    ): Promise<Outfit> {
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
