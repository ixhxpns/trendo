import type { FindOneOptions } from 'typeorm';
import { Repository } from 'typeorm';
import { Injectable } from '@nestjs/common';
import { InjectRepository } from '@nestjs/typeorm';
import { AmqpConnection } from '@golevelup/nestjs-rabbitmq';

import { Item } from '../models/item.model';
import type { UpdateItemDto } from '../dtos/update.item.dto';
import type { CreateItemDto } from '../dtos/create.item.dto';
import type { User } from '../../user/models/user.model';
import type { Subcategory } from '../../subcategory/models/subcategory.model';

@Injectable()
export class ItemRepository {
    constructor(
        @InjectRepository(Item)
        public readonly repository: Repository<Item>,
        private readonly amqp: AmqpConnection,
    ) {}

    findOneById(id: number, user: User): Promise<Item> {
        return this.findOne({ where: { id, user: { id: user.id } } });
    }

    findAllBySubcategory(subcategoryId: number, user: User): Promise<Item[]> {
        return this.repository.find({
            where: {
                subcategory: { id: subcategoryId },
                user: { id: user.id },
            },
        });
    }

    findOneByName(name: string, user: User): Promise<Item> {
        return this.findOne({ where: { name, user: { id: user.id } } });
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
        const { name, image, subcategoryId, description } = options;

        const item = this.repository.create({
            name,
            description,
            image,
            subcategory: { id: subcategoryId },
            user,
        });
        await this.repository.save(item);

        return item;
    }

    async save(item: Item): Promise<Item> {
        return this.repository.save(item);
    }
}
