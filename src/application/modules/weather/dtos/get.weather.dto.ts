// src/weather/dtos/get-weather.dto.ts
import { Type } from 'class-transformer';
import { IsLatitude, IsLongitude } from 'class-validator';

export class GetWeatherDto {
    @Type(() => Number)
    @IsLatitude()
    lat: number;

    @Type(() => Number)
    @IsLongitude()
    lon: number;
}
