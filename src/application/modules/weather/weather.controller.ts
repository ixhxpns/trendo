import { Controller, Get, Query } from '@nestjs/common';
import { ApiTags, ApiOkResponse } from '@nestjs/swagger';

import { HttpUser } from '@/common';

import { User } from '../user/models/user.model';

import { WeatherService } from './weather.service';
import { GetWeatherDto } from './dtos/get.weather.dto';

@ApiTags('Weather')
@Controller('weather')
export class WeatherController {
    constructor(private readonly weatherService: WeatherService) {}

    @Get('forecast')
    @ApiOkResponse({ description: 'Weather forecast', type: Object })
    async forecast(@Query() query: GetWeatherDto, @HttpUser() user: User) {
        const { lat, lon } = query;

        return this.weatherService.getForecast(lat, lon, user);
    }
}
