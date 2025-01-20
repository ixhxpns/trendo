import { RabbitSubscribe } from '@golevelup/nestjs-rabbitmq';
import { Injectable } from '@nestjs/common';

import { RabbitExchanges } from '@/common';

import { CodeType, RmqCodeQueues } from '../enums';
import { CodeRepository } from '../repository';
import { RmqAuthEvents } from '../../auth/enums';
import { User } from '../../user/models/user.model';
import { RmqUserEvents } from '../../user/enums/rmqs.enum';
import type { IJwtPayload } from '../../auth/interfaces';

@Injectable()
export class CodeEvents {
    constructor(private readonly repository: CodeRepository) {}

    @RabbitSubscribe({
        exchange: RabbitExchanges.EVENTS,
        routingKey: RmqAuthEvents.Forgot,
        queue: RmqCodeQueues.Forgot,
        queueOptions: {
            arguments: { ['x-queue-type']: 'quorum', ['x-delivery-limit']: 3 },
        },
    })
    async forgot(payload: User) {
        await this.repository.createAndSave(CodeType.Reset, payload);
    }

    @RabbitSubscribe({
        exchange: RabbitExchanges.EVENTS,
        routingKey: RmqUserEvents.Created,
        queue: RmqCodeQueues.Verify,
        queueOptions: {
            arguments: { ['x-queue-type']: 'quorum', ['x-delivery-limit']: 3 },
        },
    })
    async verify(user: User) {
        if (user.efaEnabled) {
            const payload: IJwtPayload = {
                sub: user.id,
                email: user.email,
                efa: user.efaEnabled,
            };
            await this.repository.createAndSave(
                CodeType.SignUp,
                user,
                false,
                payload,
            );
        }
    }
}
