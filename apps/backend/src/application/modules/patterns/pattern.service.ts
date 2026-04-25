import { AmqpConnection } from '@golevelup/nestjs-rabbitmq';
import { Injectable } from '@nestjs/common';

import { AbstractUserRelatedService } from '@/common/services/abstract.user.related.service';

import { PatternRepository } from './repository/pattern.repository';
import type { Pattern } from './models/pattern.model';

@Injectable()
export class PatternService extends AbstractUserRelatedService<Pattern> {
    constructor(amqp: AmqpConnection, patternRepository: PatternRepository) {
        super(amqp, patternRepository);
    }
}
