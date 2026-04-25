import { Repository } from 'typeorm';
import { Injectable } from '@nestjs/common';
import { InjectRepository } from '@nestjs/typeorm';
import { AmqpConnection } from '@golevelup/nestjs-rabbitmq';

import { AbstractUserRelatedRepository } from '@/common/abstract.user.related.repository';

import { Expectation } from '../models/expectation.model';

@Injectable()
export class ExpectationRepository extends AbstractUserRelatedRepository<Expectation> {
    constructor(
        @InjectRepository(Expectation) repository: Repository<Expectation>,
        amqpConnection: AmqpConnection,
    ) {
        super(repository, amqpConnection);
    }
}
