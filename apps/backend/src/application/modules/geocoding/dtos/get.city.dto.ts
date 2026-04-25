import { IsLatitude, IsLongitude } from 'class-validator';

export class GetCityDto {
    @IsLatitude()
    lat: number;

    @IsLongitude()
    lon: number;
}
