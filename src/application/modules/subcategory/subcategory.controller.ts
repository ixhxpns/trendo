import { Body, Controller, Get, HttpCode, HttpStatus } from '@nestjs/common';
import { ApiOkResponse, ApiTags } from '@nestjs/swagger';

import { HttpUser } from '@/common';
import { AllowChild } from '@/common/decorators/allow-child.decorator';

import { User } from '../user/models/user.model';

import { SubcategoryService } from './subcategory.service';

@AllowChild()
@ApiTags('Subcategory')
@Controller('subcategory')
export class SubcategoryController {
    constructor(private readonly service: SubcategoryService) {}

    @Get()
    @ApiOkResponse({ type: Body })
    @HttpCode(HttpStatus.OK)
    getSubcategories() {
        return this.service.findAll();
    }

    @Get('my')
    @ApiOkResponse({ type: Body })
    @HttpCode(HttpStatus.OK)
    getUserSubcategories(@HttpUser() user: User) {
        return this.service.findByUser(user);
    }
}
