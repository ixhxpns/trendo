import { AmqpConnection } from '@golevelup/nestjs-rabbitmq';
import { Injectable } from '@nestjs/common';

import { AbstractUserRelatedService } from '@/common/services/abstract.user.related.service';

import { StyleRepository } from './repository/style.repository';
import type { Style } from './models/style.model';

@Injectable()
export class StyleService extends AbstractUserRelatedService<Style> {
    constructor(amqp: AmqpConnection, styleRepository: StyleRepository) {
        super(amqp, styleRepository);
    }
}
