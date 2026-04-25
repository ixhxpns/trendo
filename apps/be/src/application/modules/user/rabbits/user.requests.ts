import { RabbitRPC } from '@golevelup/nestjs-rabbitmq';
import { Injectable } from '@nestjs/common';

import { RabbitExchanges } from '@/common';

import { UserRepository } from '../repository/user.repository';
import { RmqUserQueues, RmqUserRequests } from '../enums/rmqs.enum';
import { SignUpRequest } from '../../auth/dtos';
import { FindDto } from '../rmqs/find.dto';
import { UpdateDto } from '../rmqs/update.dto';
import { SignUpWithouPasswordRequest } from '../../auth/dtos/requests/signup.without.password.request';
import { User } from '../models/user.model';

@Injectable()
export class UserRequests {
    constructor(private readonly users: UserRepository) {}

    @RabbitRPC({
        exchange: RabbitExchanges.REQUESTS,
        routingKey: RmqUserRequests.Get,
        queue: RmqUserQueues.Get,
        queueOptions: {
            arguments: { ['x-queue-type']: 'quorum', ['x-delivery-limit']: 3 },
        },
    })
    async getUser(payload: FindDto) {
        return this.users.findOne({ where: payload });
    }

    @RabbitRPC({
        exchange: RabbitExchanges.REQUESTS,
        routingKey: RmqUserRequests.Update,
        queue: RmqUserQueues.Update,
        queueOptions: {
            arguments: { ['x-queue-type']: 'quorum', ['x-delivery-limit']: 3 },
        },
    })
    updateUser(payload: UpdateDto) {
        const { id, ...update } = payload;

        return this.users.repository.update(id, update);
    }

    @RabbitRPC({
        exchange: RabbitExchanges.REQUESTS,
        routingKey: RmqUserRequests.Create,
        queue: RmqUserQueues.Create,
        queueOptions: {
            arguments: { ['x-queue-type']: 'quorum', ['x-delivery-limit']: 3 },
        },
    })
    create(payload: SignUpRequest) {
        return this.users.createAndSave(payload);
    }

    @RabbitRPC({
        exchange: RabbitExchanges.REQUESTS,
        routingKey: RmqUserRequests.CreateWithoutPassword,
        queue: RmqUserQueues.CreateWithoutPassword,
        queueOptions: {
            arguments: { ['x-queue-type']: 'quorum', ['x-delivery-limit']: 3 },
        },
    })
    createWithoutPassword(payload: SignUpWithouPasswordRequest) {
        return this.users.createAndSaveWithouPassword(payload);
    }

    @RabbitRPC({
        exchange: RabbitExchanges.REQUESTS,
        routingKey: RmqUserRequests.Save,
        queue: RmqUserQueues.Save,
        queueOptions: {
            arguments: { ['x-queue-type']: 'quorum', ['x-delivery-limit']: 3 },
        },
    })
    async save(user: User) {
        return this.users.save(user);
    }
}
