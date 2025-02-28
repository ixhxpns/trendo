import { Transform } from 'class-transformer';
import {
    IsEnum,
    IsInt,
    IsNotEmpty,
    IsOptional,
    IsString,
    MaxLength,
} from 'class-validator';

import { Colors } from '../../color/enums/colors.enum';
import { Patterns } from '../../patterns/enums/patterns.enum';

export class CreateItemDto {
    @IsString()
    @IsNotEmpty()
    @MaxLength(255)
    name: string;

    @IsNotEmpty()
    @IsEnum(Colors, { message: 'Wrong color value ' })
    color: string;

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
    @MaxLength(255)
    description?: string;

    @Transform(
        ({ value }) =>
            typeof value === 'string' ? Number.parseInt(value, 10) : value,
        { toClassOnly: true },
    )
    @IsInt()
    subcategoryId: number;
}
