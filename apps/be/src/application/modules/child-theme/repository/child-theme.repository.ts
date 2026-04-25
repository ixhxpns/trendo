import { Repository } from 'typeorm';
import { Injectable } from '@nestjs/common';
import { InjectRepository } from '@nestjs/typeorm';
import { AmqpConnection } from '@golevelup/nestjs-rabbitmq';

import { AbstractUserRelatedRepository } from '@/common/abstract.user.related.repository';

import { ChildTheme } from '../models/child-theme.model';

@Injectable()
export class ChildThemeRepository extends AbstractUserRelatedRepository<ChildTheme> {
    constructor(
        @InjectRepository(ChildTheme) repository: Repository<ChildTheme>,
        amqpConnection: AmqpConnection,
    ) {
        super(repository, amqpConnection);
    }
}
