import { AmqpConnection } from '@golevelup/nestjs-rabbitmq';
import { Injectable } from '@nestjs/common';

import { AbstractUserRelatedService } from '@/common/services/abstract.user.related.service';

import type { ChildTheme } from './models/child-theme.model';
import { ChildThemeRepository } from './repository/child-theme.repository';

@Injectable()
export class ChildThemeService extends AbstractUserRelatedService<ChildTheme> {
    constructor(
        amqp: AmqpConnection,
        childThemeRepository: ChildThemeRepository,
    ) {
        super(amqp, childThemeRepository);
    }
}
