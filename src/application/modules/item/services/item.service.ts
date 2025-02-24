import { AmqpConnection } from '@golevelup/nestjs-rabbitmq';
import { Injectable } from '@nestjs/common';
import type { Pagination, IPaginationMeta } from 'nestjs-typeorm-paginate';

import { FileService } from '@/common/services/s3.service';

import type { User } from '../../user/models/user.model';
import type { IFindOptions } from '../repositories/item.repository';
import { ItemRepository } from '../repositories/item.repository';
import type { Item } from '../models/item.model';
import type { UpdateItemDto } from '../dtos/update.item.dto';
import type { CreateItemDto } from '../dtos/create.item.dto';

@Injectable()
export class ItemService {
    constructor(
        private readonly amqp: AmqpConnection,
        private readonly repository: ItemRepository,

        private readonly fileService: FileService,
    ) {}

    public async findAll(user: User): Promise<Item[]> {
        return this.repository.findAll(user);
    }

    public async findOneById(id: number, user: User): Promise<Item> {
        return this.repository.findOneById(id, user);
    }

    public async findPaginated(
        filter: IFindOptions<Item>,
        user: User,
    ): Promise<Pagination<Item, IPaginationMeta>> {
        return this.repository.findPaginated(filter, user);
    }

    public async findOne(id: number, user: User): Promise<Item> {
        return this.repository.findOneById(id, user);
    }

    async createAndSave(
        dto: CreateItemDto,
        user: User,
        file?: Express.Multer.File,
    ): Promise<Item> {
        if (file) {
            const imageUrl = await this.fileService.uploadImage(
                file,
                'items',
                user.id,
            );

            dto.image = imageUrl;
        }

        return this.repository.createAndSave(dto, user);
    }

    async updateItem(
        itemId: number,
        user: User,
        dto: UpdateItemDto,
        file?: Express.Multer.File,
    ): Promise<Item> {
        const item = await this.repository.findOneById(itemId, user);

        if (file) {
            if (item?.image) {
                await this.fileService.deleteOldImage(item.image);
            }

            const imageUrl = await this.fileService.uploadImage(
                file,
                'items',
                user.id,
            );

            dto.image = imageUrl;
        }

        return this.repository.updateItem(itemId, dto, user);
    }

    async deleteItem(itemId: number, user: User): Promise<Item> {
        return this.repository.deleteItem(itemId, user);
    }
}
