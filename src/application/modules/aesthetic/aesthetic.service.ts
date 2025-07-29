import { AmqpConnection } from '@golevelup/nestjs-rabbitmq';
import { Injectable } from '@nestjs/common';

import { AbstractUserRelatedService } from '@/common/services/abstract.user.related.service';

import type { User } from '../user/models/user.model';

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

    public async findAllLogicSex(user: User) {
        const allAesthetics = await this.repository.findAll();

        let filtered: Aesthetic[];

        if (user.gender === 'man') {
            filtered = allAesthetics.filter(
                (aesthetic) => aesthetic.sex === 'man',
            );
        } else if (user.gender === 'woman') {
            filtered = allAesthetics.filter(
                (aesthetic) => aesthetic.sex === 'woman',
            );
        } else {
            // mixed if user.gender === 'both'
            const men = allAesthetics.filter((a) => a.sex === 'man');
            const women = allAesthetics.filter((a) => a.sex === 'woman');
            const mixed = [...men, ...women].sort(() => 0.5 - Math.random());
            filtered = mixed;
        }

        return filtered.map((aesthetic) => ({
            id: aesthetic.id,
            name: aesthetic.name,
            imageUrl: aesthetic.imageUrl,
            sex: aesthetic.sex,
        }));
    }
}
