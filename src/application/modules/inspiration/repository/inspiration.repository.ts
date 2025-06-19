import type {
    FindManyOptions,
    FindOneOptions,
    FindOptionsWhere,
} from 'typeorm';
import { Between, LessThan, MoreThan, Repository } from 'typeorm';
import { BadRequestException, Injectable } from '@nestjs/common';
import { InjectRepository } from '@nestjs/typeorm';
import type {
    Pagination,
    IPaginationMeta,
    IPaginationOptions,
} from 'nestjs-typeorm-paginate';
import { paginate } from 'nestjs-typeorm-paginate';

import type { User } from '../../user/models/user.model';
import { Inspiration } from '../models/inspiration.model';
import type { CreateInspirationDto } from '../dtos/create.inspiration.dto';

export interface IFindOptions<Inspiration>
    extends FindManyOptions<Inspiration> {
    where?: FindOptionsWhere<Inspiration>;
    from?: number;
    to?: number;
    page?: number;
    limit?: number;
}

@Injectable()
export class InspirationRepository {
    constructor(
        @InjectRepository(Inspiration)
        public readonly repository: Repository<Inspiration>,
    ) {}

    async create(
        options: CreateInspirationDto,
        user: User,
    ): Promise<Inspiration> {
        const inspiration = this.repository.create({
            ...options,
            user,
        });

        return this.repository.save(inspiration);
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
        filter: IFindOptions<Inspiration>,
        user: User,
    ): Promise<Pagination<Inspiration, IPaginationMeta>> {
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

        const findOptions: FindManyOptions<Inspiration> = {
            ...other,
            where,
            order,
        };

        return paginate(this.repository, paginationOptions, findOptions);
    }

    findOneById(id: number, user: User): Promise<Inspiration> {
        return this.findOne({
            where: { id, user: { id: user.id } },
        });
    }

    findOne(options?: FindOneOptions<Inspiration>): Promise<Inspiration> {
        return this.repository.findOne(options);
    }

    findAll(user: User): Promise<Inspiration[]> {
        return this.repository.find({ where: { user: { id: user.id } } });
    }

    findForGetInspirationFromAi(user: User): Promise<Inspiration[]> {
        return this.repository
            .createQueryBuilder('inspiration')
            .select(['inspiration.id', 'inspiration.image'])
            .where('inspiration.user_id = :userId', { userId: user.id })
            .orderBy('inspiration.createdAt', 'DESC')
            .limit(10)
            .getMany();
    }

    async delete(id: number, user: User): Promise<Inspiration> {
        const inspiration = await this.findOne({
            where: { id, user: { id: user.id } },
            relations: ['user'],
        });

        if (!inspiration) {
            throw new Error(`Inspiration with id ${id} not found`);
        }

        return this.repository.remove(inspiration);
    }
}
