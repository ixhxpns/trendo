import { AmqpConnection } from '@golevelup/nestjs-rabbitmq';
import { Injectable } from '@nestjs/common';

import { AbstractUserRelatedService } from '@/common/services/abstract.user.related.service';

import { OccasionRepository } from './repository/occasion.repository';
import type { Occasion } from './models/occasion.model';

@Injectable()
export class OccasionService extends AbstractUserRelatedService<Occasion> {
    constructor(amqp: AmqpConnection, occasionRepository: OccasionRepository) {
        super(amqp, occasionRepository);
    }
}
