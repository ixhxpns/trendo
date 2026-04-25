import { Injectable } from '@nestjs/common';
import { Repository } from 'typeorm';
import { InjectRepository } from '@nestjs/typeorm';
import { AmqpConnection } from '@golevelup/nestjs-rabbitmq';

import { AbstractUserRelatedRepository } from '@/common/abstract.user.related.repository';

import { Brand } from '../models/brand.model';

@Injectable()
export class BrandRepository extends AbstractUserRelatedRepository<Brand> {
    constructor(
        @InjectRepository(Brand) repository: Repository<Brand>,
        amqpConnection: AmqpConnection,
    ) {
        super(repository, amqpConnection);
    }
}
