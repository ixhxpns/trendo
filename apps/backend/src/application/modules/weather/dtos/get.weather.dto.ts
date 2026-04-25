import { Transform, Type } from 'class-transformer';
import {
    IsInt,
    IsLatitude,
    IsLongitude,
    IsOptional,
    Min,
} from 'class-validator';

export class GetWeatherDto {
    @Type(() => Number)
    @IsLatitude()
    lat: number;

    @Type(() => Number)
    @IsLongitude()
    lon: number;

    @IsOptional()
    @Transform(({ value }) => Number(value))
    @IsInt()
    @Min(0)
    from?: number;

    @IsOptional()
    @Transform(({ value }) => Number(value))
    @IsInt()
    @Min(0)
    to?: number;
}
