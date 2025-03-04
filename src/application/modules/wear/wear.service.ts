import { Injectable } from '@nestjs/common';
import { InjectRepository } from '@nestjs/typeorm';
import { Repository } from 'typeorm';
import { AmqpConnection } from '@golevelup/nestjs-rabbitmq';

import { RabbitExchanges } from '@/common';

import type { Outfit } from '../outfit/models/outfit.model';
import { RmqOutfitRequests } from '../outfit/enums/rmqs.enum';
import type { User } from '../user/models/user.model';

import { ItemWear } from './models/item-wears.model';
import { OutfitWear } from './models/outfit-wears.model';

@Injectable()
export class WearsService {
    constructor(
        @InjectRepository(ItemWear)
        public readonly itemWearsRepository: Repository<ItemWear>,
        @InjectRepository(OutfitWear)
        public readonly outfitWearsRepository: Repository<OutfitWear>,
        private readonly amqp: AmqpConnection,
    ) {}

    async markItemAsWorn(itemId: number, user: User, date: Date) {
        const wear = this.itemWearsRepository.create({
            item: { id: itemId },
            user: { id: user.id },
            wornAt: date,
        });

        return this.itemWearsRepository.save(wear);
    }

    async markOutfitAsWorn(outfitId: number, user: User, date: Date) {
        const outfitWear = this.outfitWearsRepository.create({
            outfit: { id: outfitId },
            user: { id: user.id },
            wornAt: date,
        });

        await this.outfitWearsRepository.save(outfitWear);

        const outfit = await this.amqp.request<Outfit>({
            exchange: RabbitExchanges.REQUESTS,
            routingKey: RmqOutfitRequests.GetOneById,
            payload: { id: outfitId, user },
        });
        await Promise.all(
            outfit.items.map(async (item) =>
                this.markItemAsWorn(item.id, user, date),
            ),
        );
    }
}
