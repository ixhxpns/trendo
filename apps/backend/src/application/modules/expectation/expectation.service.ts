import { AmqpConnection } from '@golevelup/nestjs-rabbitmq';
import { Injectable } from '@nestjs/common';

import { AbstractUserRelatedService } from '@/common/services/abstract.user.related.service';

import { ExpectationRepository } from './repository/expectation.repository';
import type { Expectation } from './models/expectation.model';

@Injectable()
export class ExpectationService extends AbstractUserRelatedService<Expectation> {
    constructor(
        amqp: AmqpConnection,
        expectationRepository: ExpectationRepository,
    ) {
        super(amqp, expectationRepository);
    }
}
