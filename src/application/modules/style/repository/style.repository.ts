import { Repository } from 'typeorm';
import { Injectable } from '@nestjs/common';
import { InjectRepository } from '@nestjs/typeorm';
import { AmqpConnection } from '@golevelup/nestjs-rabbitmq';

import { AbstractUserRelatedRepository } from '@/common/abstract.user.related.repository';

import { Style } from '../models/style.model';

@Injectable()
export class StyleRepository extends AbstractUserRelatedRepository<Style> {
    constructor(
        @InjectRepository(Style) repository: Repository<Style>,
        amqpConnection: AmqpConnection,
    ) {
        super(repository, amqpConnection);
    }
}
