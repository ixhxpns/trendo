import type {
    FindManyOptions,
    FindOneOptions,
    FindOptionsWhere,
} from 'typeorm';
import { Repository } from 'typeorm';
import { Injectable } from '@nestjs/common';
import { InjectRepository } from '@nestjs/typeorm';
import { AmqpConnection } from '@golevelup/nestjs-rabbitmq';
import type {
    IPaginationMeta,
    IPaginationOptions,
    Pagination,
} from 'nestjs-typeorm-paginate';
import { paginate } from 'nestjs-typeorm-paginate';

import { DefaultItem } from '../models/default.item.model';

export interface IFindOptions<DefaultItem>
    extends FindManyOptions<DefaultItem> {
    where?: FindOptionsWhere<DefaultItem>;
    from?: number;
    to?: number;
    page?: number;
    limit?: number;
}

@Injectable()
export class DefaultItemRepository {
    constructor(
        @InjectRepository(DefaultItem)
        public readonly repository: Repository<DefaultItem>,
        private readonly amqp: AmqpConnection,
    ) {}

    public async findPaginated(
        filter: IFindOptions<DefaultItem>,
    ): Promise<Pagination<DefaultItem, IPaginationMeta>> {
        const {
            page = 1,
            limit = 100,
            order = { id: 'DESC' },
            ...other
        } = filter;

        const paginationOptions: IPaginationOptions = { page, limit };

        const where = other.where ?? {};

        const findOptions: FindManyOptions<DefaultItem> = {
            ...other,
            where,
            order,
            relations: ['subcategory', 'colors'],
        };

        return paginate(this.repository, paginationOptions, findOptions);
    }

    findOneById(id: number): Promise<DefaultItem> {
        return this.findOne({
            where: { id },
            relations: ['subcategory', 'colors'],
        });
    }

    findOne(options?: FindOneOptions<DefaultItem>): Promise<DefaultItem> {
        return this.repository.findOne(options);
    }

    findAll(): Promise<DefaultItem[]> {
        return this.repository.find();
    }
}
