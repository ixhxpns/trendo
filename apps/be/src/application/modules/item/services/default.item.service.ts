import { AmqpConnection } from '@golevelup/nestjs-rabbitmq';
import { Injectable } from '@nestjs/common';
import type { Pagination, IPaginationMeta } from 'nestjs-typeorm-paginate';

import { ItemRepository } from '../repositories/item.repository';
import type { IFindOptions } from '../repositories/item.repository';
import type { DefaultItem } from '../models/default.item.model';
import { DefaultItemRepository } from '../repositories/default.item.repository';
import type { User } from '../../user/models/user.model';
import type { Item } from '../models/item.model';
import type { CreateItemDto } from '../dtos/create.item.dto';

@Injectable()
export class DefaultItemService {
    constructor(
        private readonly amqp: AmqpConnection,
        private readonly repository: DefaultItemRepository,
        private readonly itemRepostitory: ItemRepository,
    ) {}

    public async saveToWardrobeArray(
        ids: number[],
        user: User,
    ): Promise<Item[]> {
        const items = await Promise.all(
            ids.map((id) => this.saveToWardrobe(id, user)),
        );

        return items;
    }

    public async saveToWardrobe(id: number, user: User): Promise<Item> {
        const defaultItem = await this.findOneById(id);

        const itemDto: CreateItemDto = {
            name: defaultItem.name,
            colorIds: defaultItem.colors.map((c) => c.id),
            pattern: defaultItem.pattern,
            brand: defaultItem.brand,
            image: defaultItem.image,
            description: defaultItem.description,
            subcategoryId: defaultItem.subcategory.id,
        };

        return this.itemRepostitory.createAndSave(itemDto, user);
    }

    public async findAll(): Promise<DefaultItem[]> {
        return this.repository.findAll();
    }

    public async findOneById(id: number): Promise<DefaultItem> {
        return this.repository.findOneById(id);
    }

    public async findPaginated(
        filter: IFindOptions<DefaultItem>,
    ): Promise<Pagination<DefaultItem, IPaginationMeta>> {
        return this.repository.findPaginated(filter);
    }
}
