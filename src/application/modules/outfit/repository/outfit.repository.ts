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
    Pagination,
    IPaginationMeta,
    IPaginationOptions,
} from 'nestjs-typeorm-paginate';
import { paginate } from 'nestjs-typeorm-paginate';

import { RabbitExchanges } from '@/common';

import { Outfit } from '../models/outfit.model';
import type { User } from '../../user/models/user.model';
import { RmqItemRequests } from '../../item/enums/rmqs.enum';
import type { Item } from '../../item/models/item.model';
import type { CreateOutfitDto } from '../dtos/create.outfit.dto';
import type { UpdateOutfitDto } from '../dtos/update.outfit.dto';

export interface IFindOptions<Outfit> extends FindManyOptions<Outfit> {
    where?: FindOptionsWhere<Outfit>;
    from?: number;
    to?: number;
    page?: number;
    limit?: number;
}

@Injectable()
export class OutfitRepository {
    constructor(
        @InjectRepository(Outfit)
        public readonly repository: Repository<Outfit>,
        private readonly amqp: AmqpConnection,
    ) {}

    async create(options: CreateOutfitDto, user: User): Promise<Outfit> {
        const outfit = this.repository.create({ ...options, user });

        return this.save(outfit, options, user);
    }

    async update(
        id: number,
        options: CreateOutfitDto | UpdateOutfitDto,
        user: User,
    ): Promise<Outfit> {
        const outfit = await this.repository.findOne({
            where: { id, user: { id: user.id } },
            relations: ['items', 'occasion'],
        });

        if (!outfit) {
            throw new Error(`Outfit with id ${id} not found`);
        }

        return this.save(outfit, options, user);
    }

    async save(
        outfit: Outfit,
        options: CreateOutfitDto | UpdateOutfitDto,
        user: User,
    ) {
        const updatedOutfit = Object.assign(outfit, {
            name: options.name,
            // eslint-disable-next-line unicorn/no-null
            occasion: options.occasionId ? { id: options.occasionId } : null,
        });

        if (options.itemIds) {
            const items = await this.amqp.request<Item[]>({
                exchange: RabbitExchanges.REQUESTS,
                routingKey: RmqItemRequests.GetManyByIds,
                payload: { ids: options.itemIds, user },
            });

            updatedOutfit.items = items;
        }

        const res = await this.repository.save(updatedOutfit);

        return res;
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
        filter: IFindOptions<Outfit>,
        user: User,
    ): Promise<Pagination<Outfit, IPaginationMeta>> {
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

        const findOptions: FindManyOptions<Outfit> = {
            ...other,
            where,
            order,
        };

        return paginate(this.repository, paginationOptions, findOptions);
    }

    findOneById(id: number, user: User): Promise<Outfit> {
        return this.findOne({
            where: { id, user: { id: user.id } },
            relations: { items: true },
        });
    }

    findOne(options?: FindOneOptions<Outfit>): Promise<Outfit> {
        return this.repository.findOne(options);
    }

    findAll(user: User): Promise<Outfit[]> {
        return this.repository.find({ where: { user: { id: user.id } } });
    }

    async delete(outfitId: number, user: User): Promise<Outfit> {
        const outfit = await this.findOneById(outfitId, user);

        if (!outfit) {
            throw new Error(`Outfit with id ${outfitId} not found`);
        }

        return this.repository.remove(outfit);
    }
}
