/* eslint-disable unicorn/no-null */
import { Injectable } from '@nestjs/common';
import { InjectRepository } from '@nestjs/typeorm';
import { Repository } from 'typeorm';

import { ItemWear } from '../wear/models/item-wears.model';
import type { User } from '../user/models/user.model';
import { Item } from '../item/models/item.model';

@Injectable()
export class StatisticsService {
    constructor(
        @InjectRepository(Item)
        private readonly itemRepository: Repository<Item>,
        @InjectRepository(ItemWear)
        private readonly itemWearRepository: Repository<ItemWear>,
    ) {}

    async getColorStatistics(user: User): Promise<{
        mostWornColor: string | null;
        favouriteColorRecently: string | null;
    }> {
        const mostWornQuery = this.itemWearRepository
            .createQueryBuilder('wear')
            .select('item.color', 'color')
            .addSelect('COUNT(*)', 'wearCount')
            .leftJoin('wear.item', 'item')
            .where('wear.user_id = :user_id', { user_id: user.id })
            .andWhere('wear.wornAt < now()')
            .groupBy('item.color')
            .orderBy('"wearCount"', 'DESC')
            .limit(1);

        const favRecentQuery = this.itemWearRepository
            .createQueryBuilder('wear')
            .select('item.color', 'color')
            .addSelect('COUNT(*)', 'wearCount')
            .leftJoin('wear.item', 'item')
            .where('wear.user_id = :user_id', { user_id: user.id })
            .andWhere(
                "wear.wornAt BETWEEN now() - INTERVAL '1 month' AND now()",
            )
            .groupBy('item.color')
            .orderBy('"wearCount"', 'DESC')
            .limit(1);
        const [favRecent, mostWorn] = await Promise.all([
            favRecentQuery.getRawOne<{
                color: string;
                wearCount: string;
            }>(),
            mostWornQuery.getRawOne<{
                color: string;
                wearCount: string;
            }>(),
        ]);

        return {
            mostWornColor: mostWorn ? mostWorn.color : null,
            favouriteColorRecently: favRecent ? favRecent.color : null,
        };
    }

    async getItemsByWearCount(user: User) {
        const mostWornItems = await this.itemRepository
            .createQueryBuilder('item')
            .leftJoin('item.wearsHistory', 'wear', 'wear.wornAt < now()')
            .addSelect('COUNT(wear.id)', 'wearCount')
            .where('item.user_id = :user_id', { user_id: user.id })
            //TODO: refactor this crutch
            .groupBy(
                'item.id, item__subcategory.id, item__subcategory__category.id, item__wearsHistory.id',
            )
            .orderBy('"wearCount"', 'DESC')
            .setFindOptions({
                loadEagerRelations: true,
            })
            .getMany();

        const leastWornItems = [...mostWornItems].reverse();

        return {
            mostWornItems,
            leastWornItems,
        };
    }
}
