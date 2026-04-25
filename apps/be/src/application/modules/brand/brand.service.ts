import { Injectable } from '@nestjs/common';
import { AmqpConnection } from '@golevelup/nestjs-rabbitmq';

import { AbstractUserRelatedService } from '@/common/services/abstract.user.related.service';

import { BrandRepository } from './repository/brand.repository';
import type { Brand } from './models/brand.model';

@Injectable()
export class BrandService extends AbstractUserRelatedService<Brand> {
    constructor(amqp: AmqpConnection, brandRepository: BrandRepository) {
        super(amqp, brandRepository);
    }
}
