import type {
    FindManyOptions,
    FindOneOptions,
    FindOptionsWhere,
} from 'typeorm';
import { Between, LessThan, MoreThan, /*Not,*/ Repository } from 'typeorm';
import { BadRequestException, Injectable } from '@nestjs/common';
import { InjectRepository } from '@nestjs/typeorm';
import type {
    Pagination,
    IPaginationMeta,
    IPaginationOptions,
} from 'nestjs-typeorm-paginate';
import { paginate } from 'nestjs-typeorm-paginate';

import type { User } from '../../user/models/user.model';
import { OutfitCheck } from '../models/outfit-check.model';
import type { CreateOutfitCheckDto } from '../dtos/create.outfit-check.dto';

export interface IFindOptions<OutfitCheck>
    extends FindManyOptions<OutfitCheck> {
    where?: FindOptionsWhere<OutfitCheck>;
    from?: number;
    to?: number;
    page?: number;
    limit?: number;
}

@Injectable()
export class OutfitCheckRepository {
    constructor(
        @InjectRepository(OutfitCheck)
        public readonly repository: Repository<OutfitCheck>,
    ) {}

    async create(
        options: CreateOutfitCheckDto,
        user: User,
    ): Promise<OutfitCheck> {
        const outfitCheck = this.repository.create({
            ...options,
            user,
            occasion: { id: options.occasionId },
        });

        return this.repository.save(outfitCheck);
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
        filter: IFindOptions<OutfitCheck>,
        user: User,
    ): Promise<Pagination<OutfitCheck, IPaginationMeta>> {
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

        const findOptions: FindManyOptions<OutfitCheck> = {
            ...other,
            where,
            order,
        };

        return paginate(this.repository, paginationOptions, findOptions);
    }

    findOneById(id: number, user: User): Promise<OutfitCheck> {
        return this.findOne({
            where: { id, user: { id: user.id } },
        });
    }

    findOne(options?: FindOneOptions<OutfitCheck>): Promise<OutfitCheck> {
        return this.repository.findOne(options);
    }

    findAll(user: User): Promise<OutfitCheck[]> {
        return this.repository.find({ where: { user: { id: user.id } } });
    }

    async delete(id: number, user: User): Promise<OutfitCheck> {
        const outfitCheck = await this.findOne({
            where: { id, user: { id: user.id } },
            relations: ['user'],
        });

        if (!outfitCheck) {
            throw new Error(`OutfitCheck with id ${id} not found`);
        }

        // if (outfitCheck.occasion) {
        //     const otherOutfitChecksWithSameOccasion =
        //         await this.repository.count({
        //             where: {
        //                 user: { id: user.id },
        //                 occasion: { id: outfitCheck.occasion.id },
        //                 id: Not(outfitCheck.id),
        //             },
        //         });

        //     if (otherOutfitChecksWithSameOccasion === 0) {
        //         const userWithOccasions = await this.repository.manager.findOne(
        //             User,
        //             {
        //                 where: { id: user.id },
        //                 relations: ['occasion'],
        //             },
        //         );

        //         if (userWithOccasions) {
        //             userWithOccasions.occasions =
        //                 userWithOccasions.occasions.filter(
        //                     (occasion) =>
        //                         occasion.id !== outfitCheck.occasion.id,
        //                 );
        //             await this.repository.manager.save(userWithOccasions);
        //         }
        //     }
        // }

        return this.repository.remove(outfitCheck);
    }
}
