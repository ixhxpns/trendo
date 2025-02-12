import type {
    FindManyOptions,
    FindOneOptions,
    FindOptionsWhere,
} from 'typeorm';
import { Between, LessThan, MoreThan, Repository } from 'typeorm';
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
    ) {}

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

        const paginationOptions: IPaginationOptions = { page, limit };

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

        return paginate(this.repository, paginationOptions, findOptions);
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

        return this.repository.save(item);
    }

    async deleteItem(itemId: number, user: User): Promise<Item> {
        const item = await this.findOneById(itemId, user);

        if (!item) {
            throw new Error(`Item with id ${itemId} not found`);
        }

        return this.repository.remove(item);
    }

    async createAndSave(options: CreateItemDto, user: User): Promise<Item> {
        //const { name, image, subcategoryId, description } = options;

        // const item = this.repository.create({
        //     name,
        //     description,
        //     image,
        //     subcategory: { id: subcategoryId },
        //     user,
        // });
        const item = this.repository.create({
            ...options,
            user,
            subcategory: { id: options.subcategoryId },
        });
        await this.repository.save(item);

        return item;
    }

    async save(item: Item): Promise<Item> {
        return this.repository.save(item);
    }
}
