import { RabbitRPC } from '@golevelup/nestjs-rabbitmq';
import { Injectable } from '@nestjs/common';

import { RabbitExchanges } from '@/common';

import { RmqOutfitQueues, RmqOutfitRequests } from '../enums/rmqs.enum';
import type { User } from '../../user/models/user.model';
import { OutfitRepository } from '../repository/outfit.repository';

@Injectable()
export class OutfitRequests {
    constructor(private readonly outfits: OutfitRepository) {}

    @RabbitRPC({
        exchange: RabbitExchanges.REQUESTS,
        routingKey: RmqOutfitRequests.GetOneById,
        queue: RmqOutfitQueues.GetOneById,
        queueOptions: {
            arguments: { ['x-queue-type']: 'quorum', ['x-delivery-limit']: 3 },
        },
    })
    async getOneOutfitById(payload: { id: number; user: User }) {
        const outfit = await this.outfits.findOneById(payload.id, payload.user);

        return outfit;
    }
}
