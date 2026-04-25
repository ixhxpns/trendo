import { Repository } from 'typeorm';
import { Injectable } from '@nestjs/common';
import { InjectRepository } from '@nestjs/typeorm';
import { AmqpConnection } from '@golevelup/nestjs-rabbitmq';

import { AbstractUserRelatedRepository } from '@/common/abstract.user.related.repository';

import { Color } from '../models/color.model';

@Injectable()
export class ColorRepository extends AbstractUserRelatedRepository<Color> {
    constructor(
        @InjectRepository(Color) repository: Repository<Color>,
        amqpConnection: AmqpConnection,
    ) {
        super(repository, amqpConnection);
    }
}
