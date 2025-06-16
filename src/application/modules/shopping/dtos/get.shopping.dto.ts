import { Transform } from 'class-transformer';
import {
    IsInt,
    Min,
    Max,
    IsPositive,
    IsNotEmpty,
    IsOptional,
    IsString,
    MaxLength,
} from 'class-validator';

export class GetShoppingDto {
    @IsString()
    @IsNotEmpty()
    @MaxLength(255)
    search: string;

    @IsOptional()
    @IsString()
    country?: string = 'de';

    @IsNotEmpty()
    @Transform(({ value }) => Number(value))
    @IsPositive()
    @IsInt()
    @Min(1)
    @Max(100)
    limit: number;
}
export interface IShoppingResponse {
    title: string | null;
    photo: string | null;
    brand: string | null;
    link: string | null;
    price: string | null;
    oldPrice: string | null;
}
