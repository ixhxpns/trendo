import { AmqpConnection } from '@golevelup/nestjs-rabbitmq';
import { Injectable } from '@nestjs/common';

import { AbstractUserRelatedService } from '@/common/services/abstract.user.related.service';

import { AestheticRepository } from './repository/aesthetic.repository';
import type { Aesthetic } from './models/aesthetic.model';

@Injectable()
export class AestheticService extends AbstractUserRelatedService<Aesthetic> {
    constructor(
        amqp: AmqpConnection,
        aestheticRepository: AestheticRepository,
    ) {
        super(amqp, aestheticRepository);
    }
}
