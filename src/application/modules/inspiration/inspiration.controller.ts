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
import { AbstractFilterDto } from '@/common/dtos/abstract-filter.dto';
import { AllowChild } from '@/common/decorators/allow-child.decorator';

import { User } from '../user/models/user.model';

import { InspirationService } from './inspiration.service';
import { CreateInspirationDto } from './dtos/create.inspiration.dto';
import type { Inspiration } from './models/inspiration.model';

@AllowChild()
@ApiTags('Inspiration')
@Controller('inspiration')
export class InspirationController {
    constructor(private readonly inspirationService: InspirationService) {}

    @Post('recommendation')
    @ApiOkResponse({ type: Body })
    getOutfitCheckRecommendation(@HttpUser() user: User) {
        return this.inspirationService.getInspirationFromAi(user);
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
