import { Controller, Get, Query } from '@nestjs/common';
import { ApiTags, ApiOkResponse } from '@nestjs/swagger';

import { AllowChild } from '@/common/decorators/allow-child.decorator';
import { HttpUser } from '@/common';

import { User } from '../user/models/user.model';

import { GeocodingService } from './geocoding.service';
import { GetCityDto } from './dtos/get.city.dto';

@AllowChild()
@ApiTags('geocoding')
@Controller('geocoding')
export class GeocodingController {
    constructor(private readonly geocodingService: GeocodingService) {}

    @Get('city')
    @ApiOkResponse({
        description: 'City found',
        schema: { example: { city: 'Kyiv' } },
    })
    async getCity(
        @Query() { lat, lon }: GetCityDto,
        @HttpUser() user: User,
    ): Promise<{ city: string | null }> {
        const city = await this.geocodingService.getCity(lat, lon, user);

        return { city };
    }
}
