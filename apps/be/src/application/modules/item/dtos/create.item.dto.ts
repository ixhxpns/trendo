import { Transform } from 'class-transformer';
import {
    IsArray,
    IsEnum,
    IsInt,
    IsNotEmpty,
    IsOptional,
    IsString,
    MaxLength,
} from 'class-validator';

import { Patterns } from '../../patterns/enums/patterns.enum';

export class CreateItemDto {
    @IsString()
    @IsNotEmpty()
    @MaxLength(255)
    name: string;

    @IsArray()
    @IsNotEmpty()
    @Transform(({ value }) => {
        if (Array.isArray(value)) {
            return value.map((v) => Number(v)).filter((n) => !Number.isNaN(n));
        }

        if (typeof value === 'string') {
            return value
                .split(',')
                .map((v) => Number(v.trim()))
                .filter((n) => !Number.isNaN(n));
        }

        return [];
    })
    colorIds: number[];

    @IsNotEmpty()
    @IsEnum(Patterns, { message: 'Wrong pattern value ' })
    pattern: string;

    @IsOptional()
    @IsString()
    @IsNotEmpty()
    @MaxLength(255)
    brand: string;

    @IsOptional()
    @IsString()
    @MaxLength(255)
    image?: string;

    @IsOptional()
    @IsString()
    @MaxLength(1500)
    description?: string;

    @Transform(
        ({ value }) =>
            typeof value === 'string' ? Number.parseInt(value, 10) : value,
        { toClassOnly: true },
    )
    @IsInt()
    subcategoryId: number;
}
