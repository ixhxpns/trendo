import { Repository } from 'typeorm';
import { Injectable } from '@nestjs/common';
import { InjectRepository } from '@nestjs/typeorm';
import { AmqpConnection } from '@golevelup/nestjs-rabbitmq';

import { AbstractUserRelatedRepository } from '@/common/abstract.user.related.repository';

import { Aesthetic } from '../models/aesthetic.model';

@Injectable()
export class AestheticRepository extends AbstractUserRelatedRepository<Aesthetic> {
    constructor(
        @InjectRepository(Aesthetic) repository: Repository<Aesthetic>,
        amqpConnection: AmqpConnection,
    ) {
        super(repository, amqpConnection);
    }
}
