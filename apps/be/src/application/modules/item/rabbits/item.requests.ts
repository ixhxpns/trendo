import { RabbitRPC } from '@golevelup/nestjs-rabbitmq';
import { Injectable } from '@nestjs/common';
import { In } from 'typeorm';

import { RabbitExchanges } from '@/common';

import { ItemRepository } from '../repositories/item.repository';
import { RmqItemQueues, RmqItemRequests } from '../enums/rmqs.enum';
import type { User } from '../../user/models/user.model';

@Injectable()
export class ItemRequests {
    constructor(private readonly items: ItemRepository) {}

    @RabbitRPC({
        exchange: RabbitExchanges.REQUESTS,
        routingKey: RmqItemRequests.GetManyByIds,
        queue: RmqItemQueues.GetManyByIds,
        queueOptions: {
            arguments: { ['x-queue-type']: 'quorum', ['x-delivery-limit']: 3 },
        },
    })
    async getItemsByIds(payload: { ids: number[]; user: User }) {
        const items = await this.items.findPaginated(
            {
                where: { id: In(payload.ids) },
                relations: ['subcategory', 'subcategory.category'],
            },
            payload.user,
        );

        return items.items;
    }

    @RabbitRPC({
        exchange: RabbitExchanges.REQUESTS,
        routingKey: RmqItemRequests.GetAll,
        queue: RmqItemQueues.GetAll,
        queueOptions: {
            arguments: { ['x-queue-type']: 'quorum', ['x-delivery-limit']: 3 },
        },
    })
    async getAllItems(payload: { user: User }) {
        const items = await this.items.findPaginated(
            { relations: ['subcategory', 'subcategory.category'] },
            payload.user,
        );

        return items.items;
    }
}
