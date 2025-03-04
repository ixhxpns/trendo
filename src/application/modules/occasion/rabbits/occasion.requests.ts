import { RabbitRPC } from '@golevelup/nestjs-rabbitmq';
import { Injectable } from '@nestjs/common';

import { RabbitExchanges } from '@/common';

import { RmqOccasionQueues, RmqOccasionRequests } from '../enums/rmqs.enum';
import { OccasionRepository } from '../repository/occasion.repository';

@Injectable()
export class OccasionRequests {
    constructor(private readonly occasions: OccasionRepository) {}

    @RabbitRPC({
        exchange: RabbitExchanges.REQUESTS,
        routingKey: RmqOccasionRequests.GetOneById,
        queue: RmqOccasionQueues.GetOneById,
        queueOptions: {
            arguments: { ['x-queue-type']: 'quorum', ['x-delivery-limit']: 3 },
        },
    })
    async getOccasionById(payload: { id: number }) {
        const occasions = await this.occasions.findOneById(payload.id);

        return occasions;
    }
}
