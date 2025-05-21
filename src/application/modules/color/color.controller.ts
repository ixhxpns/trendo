import {
    Body,
    Controller,
    Get,
    HttpCode,
    HttpStatus,
    ParseArrayPipe,
    Post,
    Query,
} from '@nestjs/common';
import { ApiOkResponse, ApiTags } from '@nestjs/swagger';

import { HttpUser } from '@/common';
import { AllowChild } from '@/common/decorators/allow-child.decorator';

import { User } from '../user/models/user.model';

import { ColorService } from './color.service';
import { colorOptions } from './static/color-options';

@AllowChild()
@ApiTags('Color')
@Controller('color')
export class ColorController {
    constructor(private readonly service: ColorService) {}

    @Get()
    @ApiOkResponse({ type: Body })
    @HttpCode(HttpStatus.OK)
    getStyles() {
        return this.service.findAll();
    }

    @Get('my')
    @ApiOkResponse({ type: Body })
    @HttpCode(HttpStatus.OK)
    getUserStyles(@HttpUser() user: User) {
        return this.service.findByUser(user);
    }

    @Get('/color-types')
    @ApiOkResponse({ type: User })
    @HttpCode(HttpStatus.OK)
    getColorOptions() {
        return colorOptions;
    }

    @Post()
    @ApiOkResponse({ type: Body })
    @HttpCode(HttpStatus.OK)
    updateMeasurements(
        @HttpUser() user: User,
        @Query('ids', new ParseArrayPipe({ items: Number, separator: ',' }))
        ids: number[],
    ) {
        return this.service.updateUserEntities(user, 'colors', ids);
    }
}
