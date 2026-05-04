import {
    Body,
    Controller,
    Delete,
    Get,
    Param,
    Post,
    Query,
    UploadedFile,
    UseInterceptors,
} from '@nestjs/common';
import { ApiTags, ApiOkResponse } from '@nestjs/swagger';
import { FileInterceptor } from '@nestjs/platform-express';

import { HttpUser, AllowUnauthorized } from '@/common';
import { SubscriptionCheck } from '@/common/decorators/subscription-check.decorator';
import { AbstractFilterDto } from '@/common/dtos/abstract-filter.dto';
import { multerOptions } from '@/common/multer.config';

import { User } from '../user/models/user.model';

import type { OutfitCheck } from './models/outfit-check.model';
import { OutfitCheckService } from './outfit-check.service';
import { CreateOutfitCheckDto } from './dtos/create.outfit-check.dto';
import { RecommendationDto } from './dtos/recommendation.dto';

@ApiTags('OutfitCheck')
@Controller('outfit-check')
export class OutfitCheckController {
    constructor(private readonly outfitCheckService: OutfitCheckService) {}

    @Post('non-auth-recommendation/:occasionId')
    @AllowUnauthorized()
    @ApiOkResponse({ type: Body })
    @UseInterceptors(FileInterceptor('image', multerOptions))
    getNonAuthOutfitCheckRecommendation(
        @Param('occasionId') id: number,
        @UploadedFile() file: Express.Multer.File,
        @Body() body: RecommendationDto,
    ) {
        return this.outfitCheckService.getNonAuthRecommendation(id, file, body);
    }

    @Post('recommendation')
    @ApiOkResponse({ type: Body })
    @SubscriptionCheck(['trendo_pro'])
    getOutfitCheckRecommendationSymple(@Body() data: { url: string }) {
        return this.outfitCheckService.getRecommendationSymple(data);
    }

    @Post('recommendation/:occasionId')
    @ApiOkResponse({ type: Body })
    @UseInterceptors(FileInterceptor('image', multerOptions))
    @SubscriptionCheck(['trendo_pro'])
    getOutfitCheckRecommendation(
        @HttpUser() user: User,
        @Param('occasionId') id: number,
        @UploadedFile() file: Express.Multer.File,
        @Body() body: RecommendationDto,
    ) {
        return this.outfitCheckService.getRecommendation(id, user, file, body);
    }

    @Post()
    @ApiOkResponse({ type: Body })
    create(
        @Body() createOutfitCheckDto: CreateOutfitCheckDto,
        @HttpUser() user: User,
    ) {
        return this.outfitCheckService.create(createOutfitCheckDto, user);
    }

    @Get()
    @ApiOkResponse({ type: Body })
    findAll(
        @Query() filters: AbstractFilterDto<OutfitCheck> = {},
        @HttpUser() user: User,
    ) {
        return this.outfitCheckService.findPaginated(filters, user);
    }

    @Get(':id')
    @ApiOkResponse({ type: Body })
    findOne(@Param('id') id: number, @HttpUser() user: User) {
        return this.outfitCheckService.findOne(id, user);
    }

    @Delete(':id')
    @ApiOkResponse({ type: Body })
    remove(@Param('id') id: number, @HttpUser() user: User) {
        return this.outfitCheckService.remove(id, user);
    }
}
