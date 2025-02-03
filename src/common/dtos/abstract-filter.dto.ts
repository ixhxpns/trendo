import { Transform, Type } from 'class-transformer';
import { IsIn, IsNumber, IsObject, IsOptional } from 'class-validator';
import {
    FindOptionsOrder,
    FindOptionsRelations,
    FindOptionsSelect,
    FindOptionsWhere,
} from 'typeorm';

export class AbstractFilterDto<T> {
    @IsOptional()
    @IsObject()
    @Type(() => Object)
    where?: FindOptionsWhere<T>;

    @IsOptional()
    @IsObject()
    @Type(() => Object)
    order?: FindOptionsOrder<T>;

    @IsOptional()
    @Transform(({ value }) => Number(value))
    @IsNumber()
    @IsIn([10, 20, 50, 100], {
        message: 'Limit must be one of: 10, 20, 50, 100.',
    })
    limit?: number;

    @IsOptional()
    @Transform(({ value }) => Number(value))
    @IsNumber()
    page?: number;

    @IsOptional()
    @Transform(({ value }) => Number(value))
    from?: number;

    @IsOptional()
    @Transform(({ value }) => Number(value))
    to?: number;

    @IsOptional()
    select?: FindOptionsSelect<T>;

    @IsOptional()
    relations?: FindOptionsRelations<T>;

    @IsOptional()
    loadEagerRelations?: boolean;
}
