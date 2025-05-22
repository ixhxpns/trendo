import { Body, Controller, Param, Post } from '@nestjs/common';
import { ApiOkResponse, ApiTags } from '@nestjs/swagger';

import { HttpUser } from '@/common';
import { AllowChild } from '@/common/decorators/allow-child.decorator';

import { User } from '../user/models/user.model';

import { WearsService } from './wear.service';
import { MarkWearDto } from './dtos/mark.wear.dto';

@AllowChild()
@ApiTags('Wears')
@Controller('wears')
export class WearsController {
    constructor(private readonly wearsService: WearsService) {}

    @Post('item/:itemId')
    @ApiOkResponse({ type: Body })
    async markItemAsWorn(
        @Param('itemId') itemId: number,
        @Body() body: MarkWearDto,
        @HttpUser() user: User,
    ) {
        return this.wearsService.markItemAsWorn(
            itemId,
            user,
            new Date(body.date),
        );
    }

    @Post('outfit/:outfitId')
    @ApiOkResponse({ type: Body })
    async markOutfitAsWorn(
        @Param('outfitId') outfitId: number,
        @Body() body: MarkWearDto,
        @HttpUser() user: User,
    ) {
        return this.wearsService.markOutfitAsWorn(
            outfitId,
            user,
            new Date(body.date),
        );
    }
}
