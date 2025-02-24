import { Repository } from 'typeorm';
import { Injectable } from '@nestjs/common';
import { InjectRepository } from '@nestjs/typeorm';
import { AmqpConnection } from '@golevelup/nestjs-rabbitmq';

import { AbstractUserRelatedRepository } from '@/common/abstract.user.related.repository';

import { Occasion } from '../models/occasion.model';

@Injectable()
export class OccasionRepository extends AbstractUserRelatedRepository<Occasion> {
    constructor(
        @InjectRepository(Occasion) repository: Repository<Occasion>,
        amqpConnection: AmqpConnection,
    ) {
        super(repository, amqpConnection);
    }
}
