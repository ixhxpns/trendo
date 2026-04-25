import { Repository } from 'typeorm';
import { Injectable } from '@nestjs/common';
import { InjectRepository } from '@nestjs/typeorm';
import { AmqpConnection } from '@golevelup/nestjs-rabbitmq';

import { AbstractUserRelatedRepository } from '@/common/abstract.user.related.repository';

import { Pattern } from '../models/pattern.model';

@Injectable()
export class PatternRepository extends AbstractUserRelatedRepository<Pattern> {
    constructor(
        @InjectRepository(Pattern) repository: Repository<Pattern>,
        amqpConnection: AmqpConnection,
    ) {
        super(repository, amqpConnection);
    }
}
