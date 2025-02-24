import { Injectable } from '@nestjs/common';
import { AmqpConnection } from '@golevelup/nestjs-rabbitmq';

import type { User } from '../user/models/user.model';

import type { Outfit } from './models/outfit.model';
import type { CreateOutfitDto } from './dtos/create.outfit.dto';
import type { UpdateOutfitDto } from './dtos/update.outfit.dto';
import type { IFindOptions } from './repository/outfit.repository';
import { OutfitRepository } from './repository/outfit.repository';

@Injectable()
export class OutfitService {
    constructor(
        private readonly repository: OutfitRepository,
        private readonly amqp: AmqpConnection,
    ) {}

    async create(options: CreateOutfitDto, user: User): Promise<Outfit> {
        return this.repository.create(options, user);
    }

    async update(
        id: number,
        options: CreateOutfitDto | UpdateOutfitDto,
        user: User,
    ): Promise<Outfit> {
        return this.repository.update(id, options, user);
    }

    async findPaginated(filter: IFindOptions<Outfit>, user: User) {
        return this.repository.findPaginated(filter, user);
    }

    async findOne(id: number, user: User): Promise<Outfit> {
        return this.repository.findOne({
            where: { id, user: { id: user.id } },
            relations: ['items', 'occasion'],
        });
    }

    async remove(id: number, user: User): Promise<void> {
        await this.repository.delete(id, user);
    }
}
