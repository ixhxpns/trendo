/* eslint-disable unicorn/no-null */
import { Injectable } from '@nestjs/common';
import { InjectRepository } from '@nestjs/typeorm';
import { Repository } from 'typeorm';

import { ItemWear } from '../wear/models/item-wears.model';
import type { User } from '../user/models/user.model';
import { Item } from '../item/models/item.model';
import type { Occasion } from '../occasion/models/occasion.model';
import { Calendar } from '../calendar/models/calendar.model';

@Injectable()
export class StatisticsService {
    constructor(
        @InjectRepository(Item)
        private readonly itemRepository: Repository<Item>,
        @InjectRepository(ItemWear)
        private readonly itemWearRepository: Repository<ItemWear>,

        @InjectRepository(Calendar)
        private readonly calendarRepository: Repository<Calendar>,
    ) {}

    async getColorStatistics(user: User) {
        const mostWornQuery = this.itemWearRepository
            .createQueryBuilder('wear')
            .select('color.name', 'color')
            .addSelect('color.hex', 'hex')
            .addSelect('COUNT(*)', 'wearCount')
            .leftJoin('wear.item', 'item')
            .leftJoin('item.colors', 'color')
            .where('wear.user_id = :user_id', { user_id: user.id })
            .andWhere('wear.wornAt < now()')
            .groupBy('color.name, color.hex')
            .orderBy('"wearCount"', 'DESC')
            .limit(1);

        const favRecentQuery = this.itemWearRepository
            .createQueryBuilder('wear')
            .select('color.name', 'color')
            .addSelect('color.hex', 'hex')
            .addSelect('COUNT(*)', 'wearCount')
            .leftJoin('wear.item', 'item')
            .leftJoin('item.colors', 'color')
            .where('wear.user_id = :user_id', { user_id: user.id })
            .andWhere(
                "wear.wornAt BETWEEN now() - INTERVAL '1 month' AND now()",
            )
            .groupBy('color.name, color.hex')
            .orderBy('"wearCount"', 'DESC')
            .limit(1);

        const [favRecent, mostWorn] = await Promise.all([
            favRecentQuery.getRawOne<{
                color: string;
                hex: string;
                wearCount: string;
            }>(),
            mostWornQuery.getRawOne<{
                color: string;
                hex: string;
                wearCount: string;
            }>(),
        ]);

        return {
            mostWornColor: mostWorn ? mostWorn : null,
            favouriteColorRecently: favRecent ? favRecent : null,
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
                [
                    'item.id',
                    'item__colors.id',
                    'item__subcategory.id',
                    'item__subcategory__category.id',
                    'item__subcategory__category__supercategory.id',
                    'item__wearsHistory.id',
                ].join(', '),
            )
            .having('COUNT(wear.id) > 0')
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

    async getSupercategoryStatistics(user: User): Promise<{
        totalItems: number;
        supercategories: Array<{
            supercategory: string;
            count: number;
            percentage: number;
        }>;
    }> {
        const totalItems = await this.itemRepository
            .createQueryBuilder('item')
            .where('item.user_id = :user_id', { user_id: user.id })
            .getCount();

        const supercategoryCounts = await this.itemRepository
            .createQueryBuilder('item')
            .select('supercategory.name', 'supercategory')
            .addSelect('COUNT(*)', 'count')
            .leftJoin('item.subcategory', 'subcategory')
            .leftJoin('subcategory.category', 'category')
            .leftJoin('category.supercategory', 'supercategory')
            .where('item.user_id = :user_id', { user_id: user.id })
            .groupBy('supercategory.name')
            .getRawMany<{
                supercategory: string;
                count: number;
            }>();

        const res = supercategoryCounts.map(({ supercategory, count }) => ({
            supercategory,
            count,
            percentage:
                totalItems > 0
                    ? Number(((count / totalItems) * 100).toFixed(1))
                    : 0,
        }));

        return { totalItems, supercategories: res };
    }

    async getOccasionStatistics(user: User): Promise<{
        mostWornOccasion: Occasion | null;
        leastWornOccasion: Occasion | null;
    }> {
        const occasionCounts = await this.calendarRepository
            .createQueryBuilder('calendar')
            .select('occasion.id', 'id')
            .addSelect('occasion.name', 'name')
            .addSelect('occasion.image_url', 'imageUrl')
            .addSelect('COUNT(*)', 'count')
            .leftJoin('calendar.occasion', 'occasion')
            .where('calendar.user_id = :user_id', { user_id: user.id })
            .andWhere('calendar.wear_at < NOW()')
            .groupBy('occasion.id, occasion.name')
            .orderBy('count', 'DESC')
            .getRawMany<{
                id: number;
                name: string;
                imageUrl: string;
                count: number;
            }>();

        if (occasionCounts.length === 0) {
            return {
                mostWornOccasion: null,
                leastWornOccasion: null,
            };
        }

        const mostWornOccasion = {
            id: occasionCounts[0].id,
            name: occasionCounts[0].name,
            imageUrl: occasionCounts[0].imageUrl,
        } as Occasion;

        const leastWornOccasion = {
            id: occasionCounts[occasionCounts.length - 1].id,
            name: occasionCounts[occasionCounts.length - 1].name,
            imageUrl: occasionCounts[occasionCounts.length - 1].imageUrl,
        } as Occasion;

        return {
            mostWornOccasion,
            leastWornOccasion,
        };
    }

    async getForgottenfor60daysItems(user: User): Promise<Item[]> {
        const forgottenItems = await this.itemRepository
            .createQueryBuilder('item')
            .leftJoin('item.wearsHistory', 'wear')
            .addSelect('COUNT(wear.id)', 'wearCount')
            .where('item.user_id = :user_id', { user_id: user.id })
            .andWhere("( wear.wornAt < NOW() - INTERVAL '60 days')")
            .groupBy('item.id')
            .orderBy('"wearCount"', 'DESC')
            .limit(10)
            .getMany();

        return forgottenItems;
    }

    async getAllStatistics(user: User) {
        const [
            colorStatistics,
            itemsByWearCount,
            supercategoryStatistics,
            occasionStatistics,
            forgottenfor60daysItems,
        ] = await Promise.all([
            this.getColorStatistics(user),
            this.getItemsByWearCount(user),
            this.getSupercategoryStatistics(user),
            this.getOccasionStatistics(user),
            this.getForgottenfor60daysItems(user),
        ]);

        return {
            colorStatistics,
            itemsByWearCount,
            supercategoryStatistics,
            occasionStatistics,
            forgottenfor60daysItems,
        };
    }
}
