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

import { BrandService } from './brand.service';

@AllowChild()
@ApiTags('Brand')
@Controller('brand')
export class BrandController {
    constructor(private readonly service: BrandService) {}

    @Get()
    @ApiOkResponse({ type: Body })
    @HttpCode(HttpStatus.OK)
    getAllBrands() {
        return this.service.findAll();
    }

    @Get('my')
    @ApiOkResponse({ type: Body })
    @HttpCode(HttpStatus.OK)
    getUserBrands(@HttpUser() user: User) {
        return this.service.findByUser(user);
    }

    @Post()
    @ApiOkResponse({ type: Body })
    @HttpCode(HttpStatus.OK)
    updateUserBrands(
        @HttpUser() user: User,
        @Query('ids', new ParseArrayPipe({ items: Number, separator: ',' }))
        ids: number[],
    ) {
        return this.service.updateUserEntities(user, 'brands', ids);
    }
}
