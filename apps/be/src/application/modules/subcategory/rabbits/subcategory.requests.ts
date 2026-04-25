import { RabbitRPC } from '@golevelup/nestjs-rabbitmq';
import { Injectable } from '@nestjs/common';

import { RabbitExchanges } from '@/common';

import { SubcategoryService } from '../subcategory.service';
import {
    RmqSubcategoryQueues,
    RmqSubcategoryRequests,
} from '../enums/rmqs.enum';

@Injectable()
export class SubcategoryRequests {
    constructor(private readonly subcategoryService: SubcategoryService) {}

    @RabbitRPC({
        exchange: RabbitExchanges.REQUESTS,
        routingKey: RmqSubcategoryRequests.GetOne,
        queue: RmqSubcategoryQueues.GetOne,
        queueOptions: {
            arguments: { ['x-queue-type']: 'quorum', ['x-delivery-limit']: 3 },
        },
    })
    async getItemsByIds(payload: { name: string }) {
        const subcategory = await this.subcategoryService.findOneByName(
            payload.name,
        );

        return subcategory;
    }
}
