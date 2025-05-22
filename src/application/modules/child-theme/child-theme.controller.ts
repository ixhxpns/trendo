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

import { ChildThemeService } from './child-theme.service';

@AllowChild()
@ApiTags('ChildTheme')
@Controller('child-theme')
export class ChildThemeController {
    constructor(private readonly service: ChildThemeService) {}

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

    @Post()
    @ApiOkResponse({ type: Body })
    @HttpCode(HttpStatus.OK)
    updateMeasurements(
        @HttpUser() user: User,
        @Query('ids', new ParseArrayPipe({ items: Number, separator: ',' }))
        ids: number[],
    ) {
        return this.service.updateUserEntities(user, 'childThemes', ids);
    }
}
