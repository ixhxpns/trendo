import { Body, Controller, Get } from '@nestjs/common';
import { ApiOkResponse, ApiTags } from '@nestjs/swagger';

import { HttpUser } from '@/common';

import { User } from '../user/models/user.model';

import { StatisticsService } from './statistics.service';

@ApiTags('Statistics')
@Controller('statistics')
export class StatisticsController {
    constructor(private readonly statisticsService: StatisticsService) {}

    @Get('colors')
    @ApiOkResponse({ type: Body })
    async getColorStatistics(@HttpUser() user: User) {
        return this.statisticsService.getColorStatistics(user);
    }

    @Get('wears')
    @ApiOkResponse({ type: Body })
    async getItemsByWearCount(@HttpUser() user: User) {
        return this.statisticsService.getItemsByWearCount(user);
    }
}
