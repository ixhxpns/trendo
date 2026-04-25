import { AmqpConnection } from '@golevelup/nestjs-rabbitmq';
import {
    Injectable,
    Logger,
    BadRequestException,
    ForbiddenException,
    ServiceUnavailableException,
} from '@nestjs/common';
import { HttpService } from '@nestjs/axios';
import type { Pagination, IPaginationMeta } from 'nestjs-typeorm-paginate';
import { lastValueFrom } from 'rxjs';
import { catchError } from 'rxjs/operators';
import { InjectRepository } from '@nestjs/typeorm';
import { Repository } from 'typeorm';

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
import { Color } from '../../color/models/color.model';

@Injectable()
export class ItemService {
    private readonly logger = new Logger(ItemService.name);

    constructor(
        private readonly http: HttpService,
        private readonly amqp: AmqpConnection,
        private readonly config: AppConfigService,
        private readonly repository: ItemRepository,
        private readonly fileService: FileService,

        @InjectRepository(Color)
        private readonly colorRepository: Repository<Color>,
    ) {}

    async getNotWearedStatistic(user: User) {
        const res = await this.repository.getNotWearedStatistic(user);

        return res;
    }

    public async recognizeAi(file: Express.Multer.File, user: User) {
        try {
            if (!file) {
                throw new BadRequestException('Image file is required');
            }

            const url = await this.fileService.uploadImage512x512(
                file,
                'items',
                user.id,
            );

            const aiApiUrl = this.config.aiApiConfig.recognitionUrl;

            if (!aiApiUrl) {
                throw new ServiceUnavailableException(
                    'AI service configuration is missing',
                );
            }

            this.logger.debug(
                `Sending recognition request to AI service: ${aiApiUrl}`,
            );

            const response = await lastValueFrom(
                this.http
                    .post(
                        aiApiUrl,
                        { url },
                        {
                            timeout: 30_000,
                            headers: {
                                // eslint-disable-next-line @typescript-eslint/naming-convention
                                'Content-Type': 'application/json',
                            },
                        },
                    )
                    .pipe(
                        catchError((error) => {
                            this.logger.error(
                                `AI recognition failed: ${error.message}`,
                                error.stack,
                            );

                            if (error.response) {
                                this.logger.error(
                                    'AI service response:',
                                    error.response.data,
                                );
                            }

                            throw new ServiceUnavailableException(
                                'Image recognition service is temporarily unavailable',
                            );
                        }),
                    ),
            );

            if (!response.data?.message?.subcategory) {
                throw new BadRequestException(
                    'Invalid response from AI service',
                );
            }

            const subcategory = await this.amqp
                .request<Subcategory>({
                    exchange: RabbitExchanges.REQUESTS,
                    routingKey: RmqSubcategoryRequests.GetOne,
                    payload: { name: response.data.message.subcategory },
                })
                .catch((error) => {
                    this.logger.error(
                        `Failed to get subcategory: ${error.message}`,
                    );

                    throw new BadRequestException(
                        'Invalid subcategory from AI service',
                    );
                });
            let colors: Color[] = await Promise.all(
                response.data.message.color.map((color) =>
                    this.colorRepository.findOneBy({ name: color }),
                ),
            );

            if (colors.length === 0) {
                const defaultColor = await this.colorRepository.findOneBy({
                    name: 'Other',
                });
                colors = [defaultColor];
            }

            return {
                ...response.data.message,
                url,
                color: colors,
                subcategory,
            };
        } catch (error) {
            this.logger.error(
                `Recognition failed: ${error.message}`,
                error.stack,
            );

            if (
                error instanceof BadRequestException ||
                error instanceof ServiceUnavailableException
            ) {
                throw error;
            }

            throw new ServiceUnavailableException(
                'Unable to process image recognition request',
            );
        }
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
        // restrict create new item when unsubscriber has currently more  10  items
        let hasSubscribtion = true;

        if (!user || !user?.subscription) {
            hasSubscribtion = false;
        }

        const now = new Date();
        const endDate = new Date(user?.subscription?.endDate);

        if (endDate < now) {
            hasSubscribtion = false;
        }

        if (!hasSubscribtion) {
            const items = await this.findAll(user);

            if (items.length > 50) {
                throw new ForbiddenException(
                    'Your subscription settings do not allow you to create more than 10 units ',
                );
            }
        }
        ////

        if (file) {
            const imageUrl = await this.fileService.uploadImage512x512(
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

            const imageUrl = await this.fileService.uploadImage512x512(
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
