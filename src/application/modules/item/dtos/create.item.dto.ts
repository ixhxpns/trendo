import { Transform } from 'class-transformer';
import {
    IsInt,
    IsNotEmpty,
    IsOptional,
    IsString,
    MaxLength,
} from 'class-validator';

export class CreateItemDto {
    @IsString()
    @IsNotEmpty()
    @MaxLength(255)
    name: string;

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
