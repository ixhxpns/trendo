import {
    Body,
    Controller,
    Delete,
    Get,
    Param,
    Post,
    Query,
} from '@nestjs/common';
import { ApiTags, ApiOkResponse } from '@nestjs/swagger';

import { HttpUser } from '@/common';
import { SubscriptionCheck } from '@/common/decorators/subscription-check.decorator';
import { AbstractFilterDto } from '@/common/dtos/abstract-filter.dto';

import { User } from '../user/models/user.model';

import { InspirationService } from './inspiration.service';
import { CreateInspirationDto } from './dtos/create.inspiration.dto';
import type { Inspiration } from './models/inspiration.model';

@ApiTags('Inspiration')
@Controller('inspiration')
export class InspirationController {
    constructor(private readonly inspirationService: InspirationService) {}

    @Post('recommendation')
    @ApiOkResponse({ type: Body })
    @SubscriptionCheck(['trendo_pro'])
    getOutfitCheckRecommendation(@HttpUser() user: User) {
        return this.inspirationService.getInspirationFromAi(user);
    }

    @Post('recommendation-input')
    @ApiOkResponse({ type: Body })
    @SubscriptionCheck(['trendo_pro'])
    getOutfitCheckRecommendationInput(
        @HttpUser() user: User,
        @Body() body: { query: string },
    ) {
        return this.inspirationService.getInspirationInputFromAi(user, body);
    }

    @Post()
    @ApiOkResponse({ type: Body })
    create(@Body() dto: CreateInspirationDto, @HttpUser() user: User) {
        return this.inspirationService.create(dto, user);
    }

    @Get()
    @ApiOkResponse({ type: Body })
    findAll(
        @Query() filters: AbstractFilterDto<Inspiration> = {},
        @HttpUser() user: User,
    ) {
        return this.inspirationService.findPaginated(filters, user);
    }

    @Get(':id')
    @ApiOkResponse({ type: Body })
    findOne(@Param('id') id: number, @HttpUser() user: User) {
        return this.inspirationService.findOne(id, user);
    }

    @Delete(':id')
    @ApiOkResponse({ type: Body })
    remove(@Param('id') id: number, @HttpUser() user: User) {
        return this.inspirationService.remove(id, user);
    }
}
