import {
    Body,
    Controller,
    Delete,
    Get,
    Param,
    Post,
    Query,
    ParseArrayPipe,
} from '@nestjs/common';
import { ApiTags, ApiOkResponse } from '@nestjs/swagger';

import { HttpUser } from '@/common';
import { SubscriptionCheck } from '@/common/decorators/subscription-check.decorator';
import { AbstractFilterDto } from '@/common/dtos/abstract-filter.dto';

import { User } from '../user/models/user.model';

import { CreateOutfitDto } from './dtos/create.outfit.dto';
import { UpdateOutfitDto } from './dtos/update.outfit.dto';
import { OutfitService } from './outfit.service';
import type { Outfit } from './models/outfit.model';

@ApiTags('Outfit')
@Controller('outfit')
export class OutfitController {
    constructor(private readonly outfitService: OutfitService) {}

    @Post()
    @ApiOkResponse({ type: Body })
    create(@Body() createOutfitDto: CreateOutfitDto, @HttpUser() user: User) {
        return this.outfitService.create(createOutfitDto, user);
    }

    @Get('recommendation/selected/:occasionId')
    @ApiOkResponse({ type: Body })
    @SubscriptionCheck(['trendo_pro'])
    getRecommendationForSelectedItems(
        @HttpUser() user: User,
        @Param('occasionId') id: number,
        @Query('itemIds', new ParseArrayPipe({ items: Number, separator: ',' }))
        itemIds: number[],
        @Query('photo') photo?: string,
    ) {
        return this.outfitService.getRecommendationForSelectedItems(
            id,
            itemIds,
            user,
            { photo },
        );
    }

    @Get('recommendation/:occasionId')
    @ApiOkResponse({ type: Body })
    @SubscriptionCheck(['trendo_pro'])
    getRecommendation(
        @HttpUser() user: User,
        @Param('occasionId') id: number,
        @Query('photo') photo?: string,
    ) {
        return this.outfitService.getRecommendationForAllItems(id, user, {
            photo,
        });
    }

    @Get('not-weared')
    @ApiOkResponse({ type: Body })
    getNotWearedStatistic(@HttpUser() user: User) {
        return this.outfitService.getNotWearedStatistic(user);
    }

    @Get()
    @ApiOkResponse({ type: Body })
    findAll(
        @Query() filters: AbstractFilterDto<Outfit> = {},
        @HttpUser() user: User,
    ) {
        return this.outfitService.findPaginated(filters, user);
    }

    @Get(':id')
    @ApiOkResponse({ type: Body })
    findOne(@Param('id') id: number, @HttpUser() user: User) {
        return this.outfitService.findOne(id, user);
    }

    @Post(':id')
    @ApiOkResponse({ type: Body })
    update(
        @Param('id') id: number,
        @Body() updateOutfitDto: UpdateOutfitDto,
        @HttpUser() user: User,
    ) {
        return this.outfitService.update(id, updateOutfitDto, user);
    }

    @Delete(':id')
    @ApiOkResponse({ type: Body })
    remove(@Param('id') id: number, @HttpUser() user: User) {
        return this.outfitService.remove(id, user);
    }
}
