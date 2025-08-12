import type {
    FindManyOptions,
    FindOneOptions,
    FindOptionsWhere,
} from 'typeorm';
import { Between, In, LessThan, MoreThan, Repository } from 'typeorm';
import { BadRequestException, Injectable } from '@nestjs/common';
import { InjectRepository } from '@nestjs/typeorm';
import { AmqpConnection } from '@golevelup/nestjs-rabbitmq';
import type {
    IPaginationMeta,
    IPaginationOptions,
    Pagination,
} from 'nestjs-typeorm-paginate';
import { paginate } from 'nestjs-typeorm-paginate';

import { Item } from '../models/item.model';
import type { UpdateItemDto } from '../dtos/update.item.dto';
import type { CreateItemDto } from '../dtos/create.item.dto';
import type { User } from '../../user/models/user.model';
import type { Subcategory } from '../../subcategory/models/subcategory.model';
import { Color } from '../../color/models/color.model';

export interface IFindOptions<Item> extends FindManyOptions<Item> {
    where?: FindOptionsWhere<Item>;
    from?: number;
    to?: number;
    page?: number;
    limit?: number;
}

@Injectable()
export class ItemRepository {
    constructor(
        @InjectRepository(Item)
        public readonly repository: Repository<Item>,
        private readonly amqp: AmqpConnection,
        @InjectRepository(Color)
        public readonly colorsRepository: Repository<Color>,
    ) {}

    async getNotWearedStatistic(user: User) {
        const neverWornQuery = this.repository
            .createQueryBuilder('item')
            .leftJoinAndSelect('item.subcategory', 'subcategory')
            .leftJoin('item.wearsHistory', 'itemWear')
            .where('item.user = :userId', { userId: user.id })
            .andWhere('itemWear.wornAt IS NULL')
            .getMany();

        const notWorn90DaysQuery = this.repository
            .createQueryBuilder('item')
            .leftJoinAndSelect('item.subcategory', 'subcategory')
            .leftJoin('item.wearsHistory', 'itemWear')
            .where('item.user = :userId', { userId: user.id })
            .groupBy('item.id, subcategory.id')
            .having("MAX(itemWear.wornAt) < NOW() - INTERVAL '90 days'")
            .getMany();

        const notWorn60DaysQuery = this.repository
            .createQueryBuilder('item')
            .leftJoinAndSelect('item.subcategory', 'subcategory')
            .leftJoin('item.wearsHistory', 'itemWear')
            .where('item.user = :userId', { userId: user.id })
            .groupBy('item.id, subcategory.id')
            .having("MAX(itemWear.wornAt) < NOW() - INTERVAL '60 days'")
            .andHaving("MAX(itemWear.wornAt) >= NOW() - INTERVAL '90 days'")
            .getMany();

        const notWorn30DaysQuery = this.repository
            .createQueryBuilder('item')
            .leftJoinAndSelect('item.subcategory', 'subcategory')
            .leftJoin('item.wearsHistory', 'itemWear')
            .where('item.user = :userId', { userId: user.id })
            .groupBy('item.id, subcategory.id')
            .having("MAX(itemWear.wornAt) < NOW() - INTERVAL '30 days'")
            .andHaving("MAX(itemWear.wornAt) >= NOW() - INTERVAL '60 days'")
            .getMany();

        const [neverWorn, notWorn90Days, notWorn60Days, notWorn30Days] =
            await Promise.all([
                neverWornQuery,
                notWorn90DaysQuery,
                notWorn60DaysQuery,
                notWorn30DaysQuery,
            ]);

        return {
            neverWorn,
            notWorn90Days,
            notWorn60Days,
            notWorn30Days,
        };
    }

    createDateFilter(from?: number, to?: number) {
        if (from && to) {
            if (from > to) {
                throw new BadRequestException(
                    "'from' cannot be greater than 'to'",
                );
            }

            return Between(new Date(from), new Date(to));
        } else if (from) {
            return MoreThan(new Date(from));
        } else if (to) {
            return LessThan(new Date(to));
        }
    }

    public async findPaginated(
        filter: IFindOptions<Item>,
        user: User,
    ): Promise<Pagination<Item, IPaginationMeta>> {
        const {
            page = 1,
            limit = 100,
            order = { id: 'DESC' },
            from,
            to,
            ...other
        } = filter;

        // restrict view 50 count items for unsubscribers
        let limitBasic = limit;
        let pageBasic = page;
        let maxAvailableItems = limit;

        if (!user || !user?.subscription) {
            limitBasic = 50;
            pageBasic = 1;
            maxAvailableItems = 50;
        }

        const now = new Date();
        const endDate = new Date(user?.subscription?.endDate);

        if (endDate < now) {
            limitBasic = 50;
            pageBasic = 1;
            maxAvailableItems = 50;
        }
        ////

        const paginationOptions: IPaginationOptions = {
            page: pageBasic,
            limit: limitBasic,
        };

        const where = other.where ?? {};
        where.user = { id: user.id };

        const dateFilter = this.createDateFilter(from, to);

        if (dateFilter) {
            where.createdAt = dateFilter;
        }

        const findOptions: FindManyOptions<Item> = {
            ...other,
            where,
            order,
        };

        const paginatedResult = await paginate(
            this.repository,
            paginationOptions,
            findOptions,
        );
        paginatedResult.meta.maxAvailableItems = maxAvailableItems;

        return paginatedResult;
    }

    findOneById(id: number, user: User): Promise<Item> {
        return this.findOne({ where: { id, user: { id: user.id } } });
    }

    findOne(options?: FindOneOptions<Item>): Promise<Item> {
        return this.repository.findOne(options);
    }

    findAll(user: User): Promise<Item[]> {
        return this.repository.find({ where: { user: { id: user.id } } });
    }

    async updateItem(
        itemId: number,
        updateItemDto: UpdateItemDto,
        user: User,
    ): Promise<Item> {
        const item = await this.findOneById(itemId, user);

        if (!item) {
            throw new Error(`Item with id ${itemId} not found`);
        }

        Object.assign(item, updateItemDto);

        if (updateItemDto.subcategoryId) {
            item.subcategory = {
                id: updateItemDto.subcategoryId,
            } as Subcategory;
        }

        if (updateItemDto.colorIds) {
            const colors = await this.colorsRepository.findBy({
                id: In(updateItemDto.colorIds),
            });
            item.colors = colors;
        }

        // return this.repository.save(item); // prev response
        const savedItem = await this.repository.save(item);

        return this.findOne({
            where: { id: savedItem.id },
            relations: ['subcategory', 'colors'],
        });
    }

    async deleteItem(itemId: number, user: User): Promise<Item> {
        const item = await this.findOneById(itemId, user);

        if (!item) {
            throw new Error(`Item with id ${itemId} not found`);
        }

        return this.repository.remove(item);
    }

    async createAndSave(options: CreateItemDto, user: User): Promise<Item> {
        const item = this.repository.create({
            ...options,
            user: { id: user.id },
            subcategory: { id: options.subcategoryId },
        });

        if (options.colorIds) {
            const colors = await this.colorsRepository.findBy({
                id: In(options.colorIds),
            });
            item.colors = colors;
        }

        const savedItem = await this.repository.save(item);

        return this.findOne({
            where: { id: savedItem.id },
            relations: ['subcategory', 'colors'],
        });
    }

    async save(item: Item): Promise<Item> {
        return this.repository.save(item);
    }
}
