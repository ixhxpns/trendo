import type { FindManyOptions, FindOneOptions } from 'typeorm';
import { In, Repository } from 'typeorm';
import { Injectable } from '@nestjs/common';
import { AmqpConnection } from '@golevelup/nestjs-rabbitmq';
import { plainToInstance } from 'class-transformer';

import type { AbstractEntity } from '@/common';
import { RabbitExchanges } from '@/common';
import { RmqUserRequests } from '@/application/modules/user/enums/rmqs.enum';
import { User } from '@/application/modules/user/models/user.model';

@Injectable()
export abstract class AbstractUserRelatedRepository<
    T extends AbstractEntity & { users?: User[] },
> {
    protected _repository: Repository<T>;

    constructor(
        repository: Repository<T>,
        private readonly amqp: AmqpConnection,
    ) {
        this._repository = repository;
    }

    findOneById(id: number): Promise<T> {
        return this.findOne({ where: { id } } as FindOneOptions<T>);
    }

    async findByUser(user: User): Promise<T[]> {
        return this._repository.find({
            where: { users: { id: user.id } } as never,
        });
    }

    findOne(options?: FindOneOptions<T>): Promise<T> {
        return this._repository.findOne(options);
    }

    findAll(): Promise<T[]> {
        return this._repository.find();
    }

    async updateUserEntities(
        userId: number,
        relation: string,
        entityIds: number[],
    ): Promise<User> {
        const user = await this.amqp.request<User>({
            exchange: RabbitExchanges.REQUESTS,
            routingKey: RmqUserRequests.Get,
            payload: { id: userId },
        });

        if (!user) {
            throw new Error(`User with id ${userId} not found`);
        }

        const entities = await this._repository.find({
            where: { id: In(entityIds) },
        } as FindManyOptions<T>);

        user[relation] = entities;

        const updatedUser = await this.amqp.request<User>({
            exchange: RabbitExchanges.REQUESTS,
            routingKey: RmqUserRequests.Save,
            payload: user,
        });

        return plainToInstance(User, updatedUser);
    }
}
