import { Injectable } from '@nestjs/common';
import { AmqpConnection } from '@golevelup/nestjs-rabbitmq';

import type { AbstractEntity } from '@/common';
import type { User } from '@/application/modules/user/models/user.model';

import { AbstractUserRelatedRepository } from '../abstract.user.related.repository';

@Injectable()
export abstract class AbstractUserRelatedService<T extends AbstractEntity> {
    constructor(
        protected readonly amqp: AmqpConnection,
        protected readonly repository: AbstractUserRelatedRepository<T>,
    ) {}

    public async findAll(): Promise<T[]> {
        return this.repository.findAll();
    }

    public async findByUser(user: User): Promise<T[]> {
        return this.repository.findByUser(user);
    }

    public async updateUserEntities(
        user: User,
        relation: string,
        entityIds: number[],
    ): Promise<User> {
        return this.repository.updateUserEntities(user.id, relation, entityIds);
    }
}
