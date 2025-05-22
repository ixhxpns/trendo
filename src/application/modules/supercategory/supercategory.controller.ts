import { Body, Controller, Get, HttpCode, HttpStatus } from '@nestjs/common';
import { ApiOkResponse, ApiTags } from '@nestjs/swagger';

import { HttpUser } from '@/common';
import { AllowChild } from '@/common/decorators/allow-child.decorator';

import { User } from '../user/models/user.model';

import { SupercategoryService } from './supercategory.service';

@AllowChild()
@ApiTags('Supercategory')
@Controller('supercategory')
export class SupercategoryController {
    constructor(private readonly service: SupercategoryService) {}

    @Get()
    @ApiOkResponse({ type: Body })
    @HttpCode(HttpStatus.OK)
    getCategories() {
        return this.service.findAll();
    }

    @Get('my')
    @ApiOkResponse({ type: Body })
    @HttpCode(HttpStatus.OK)
    getUserCategories(@HttpUser() user: User) {
        return this.service.findByUser(user);
    }
}
