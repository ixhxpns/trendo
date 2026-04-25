import { RabbitRPC } from '@golevelup/nestjs-rabbitmq';
import { Injectable } from '@nestjs/common';

import { RabbitExchanges } from '@/common';

import { RmqCodeRequests } from '../enums';
import { CodeRepository } from '../repository';
import { CreateCodeRMQ } from '../dtos/rmqs/create.rmq';
import { FindCodeRmq } from '../dtos/rmqs/find.rmq';

@Injectable()
export class CodeRequest {
    constructor(private readonly repository: CodeRepository) {}

    @RabbitRPC({
        exchange: RabbitExchanges.REQUESTS,
        routingKey: RmqCodeRequests.Create,
        queue: RmqCodeRequests.Create,
        queueOptions: {
            arguments: { ['x-queue-type']: 'quorum', ['x-delivery-limit']: 3 },
        },
    })
    create(payload: CreateCodeRMQ) {
        return this.repository.createAndSave(
            payload.type,
            payload.user,
            payload.isInfinite,
            payload.metadata,
        );
    }

    @RabbitRPC({
        exchange: RabbitExchanges.REQUESTS,
        routingKey: RmqCodeRequests.Get,
        queue: RmqCodeRequests.Get,
        queueOptions: {
            arguments: { ['x-queue-type']: 'quorum', ['x-delivery-limit']: 3 },
        },
    })
    async get(payload: FindCodeRmq) {
        return this.repository.findOneByCode(payload.value, payload.type);
    }
}
