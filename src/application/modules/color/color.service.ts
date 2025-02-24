import { AmqpConnection } from '@golevelup/nestjs-rabbitmq';
import { Injectable } from '@nestjs/common';

import { AbstractUserRelatedService } from '@/common/services/abstract.user.related.service';

import { ColorRepository } from './repository/color.repository';
import type { Color } from './models/color.model';

@Injectable()
export class ColorService extends AbstractUserRelatedService<Color> {
    constructor(amqp: AmqpConnection, colorRepository: ColorRepository) {
        super(amqp, colorRepository);
    }
}
