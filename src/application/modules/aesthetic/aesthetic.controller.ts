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

import { AestheticService } from './aesthetic.service';

@ApiTags('Aesthetic')
@Controller('aesthetic')
export class AestheticController {
    constructor(private readonly service: AestheticService) {}

    @Get()
    @ApiOkResponse({ type: Body })
    @HttpCode(HttpStatus.OK)
    getAesthetics(@HttpUser() user: User) {
        return this.service.findAllLogicSex(user);
    }

    @Get('my')
    @ApiOkResponse({ type: Body })
    @HttpCode(HttpStatus.OK)
    getUserAesthetics(@HttpUser() user: User) {
        return this.service.findByUser(user);
    }

    @Post()
    @ApiOkResponse({ type: Body })
    @HttpCode(HttpStatus.OK)
    updateUserAesthetics(
        @HttpUser() user: User,
        @Query('ids', new ParseArrayPipe({ items: Number, separator: ',' }))
        ids: number[],
    ) {
        return this.service.updateUserEntities(user, 'aesthetics', ids);
    }
}
