import type {
    EntitySubscriberInterface,
    InsertEvent,
    UpdateEvent,
} from 'typeorm';
import { EventSubscriber, DataSource } from 'typeorm';
import { Injectable } from '@nestjs/common';
import { InjectDataSource } from '@nestjs/typeorm';

import { hash } from '@/common';
import { AppConfigService } from '@/common/services/app-config.service';

import { User } from '../models/user.model';

@Injectable()
@EventSubscriber()
export class UserSubscriber implements EntitySubscriberInterface<User> {
    constructor(
        @InjectDataSource() private readonly dataSource: DataSource,
        private readonly config: AppConfigService,
    ) {
        this.dataSource.subscribers.push(this);
    }

    listenTo() {
        return User;
    }

    beforeInsert(event: InsertEvent<User>): void {
        if (event.entity.password) {
            event.entity.hashPassword(event.entity.password);
        }
    }

    beforeUpdate(event: UpdateEvent<User>): void {
        if (
            event.entity.password &&
            event.entity.password !== event.entity.tempPassword
        ) {
            event.entity.password = hash(event.entity.password as string);
        }
    }

    afterLoad(entity: User): void {
        entity.tempPassword = entity.password;
    }
}
