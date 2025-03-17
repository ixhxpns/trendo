import { AmqpConnection } from '@golevelup/nestjs-rabbitmq';
import { Injectable } from '@nestjs/common';
import { HttpService } from '@nestjs/axios';
import type { Pagination, IPaginationMeta } from 'nestjs-typeorm-paginate';
import { lastValueFrom } from 'rxjs';

import { FileService } from '@/common/services/s3.service';
import { AppConfigService } from '@/common/services/app-config.service';
import { RabbitExchanges } from '@/common';

import type { User } from '../../user/models/user.model';
import type { IFindOptions } from '../repositories/item.repository';
import { ItemRepository } from '../repositories/item.repository';
import type { Item } from '../models/item.model';
import type { UpdateItemDto } from '../dtos/update.item.dto';
import type { CreateItemDto } from '../dtos/create.item.dto';
import type { Subcategory } from '../../subcategory/models/subcategory.model';
import { RmqSubcategoryRequests } from '../../subcategory/enums/rmqs.enum';

@Injectable()
export class ItemService {
    constructor(
        private readonly http: HttpService,
        private readonly amqp: AmqpConnection,
        private readonly config: AppConfigService,
        private readonly repository: ItemRepository,

        private readonly fileService: FileService,
    ) {}

    async getNotWearedStatistic(user: User) {
        const res = await this.repository.getNotWearedStatistic(user);

        return res;
    }

    //TODO Uncomment this before AWS deploy
    // eslint-disable-next-line @typescript-eslint/no-unused-vars
    public async recognizeAi(file: Express.Multer.File) {
        //const url = await this.fileService.uploadImage(file, 'items', user.id);
        const url =
            'https://www.universalstandard.com/cdn/shop/products/US20093L_LIGHT_BLUE_0007.jpg?v=1695482960&width=1000';
        const aiApiUrl = this.config.aiApiConfig.recognitionUrl;
        const data = {
            url,
        };
        const response = await lastValueFrom(this.http.post(aiApiUrl, data));

        const subcategory = await this.amqp.request<Subcategory>({
            exchange: RabbitExchanges.REQUESTS,
            routingKey: RmqSubcategoryRequests.GetOne,
            payload: { name: response.data.message.subcategory },
        });

        const res = { ...response.data.message, url, subcategory };

        return res;
    }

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
