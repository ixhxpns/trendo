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

import { User } from '../user/models/user.model';

import { StyleService } from './style.service';

@ApiTags('Style')
@Controller('style')
export class StyleController {
    constructor(private readonly service: StyleService) {}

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
        return this.service.updateUserEntities(user, 'styles', ids);
    }
}
