import { Body, Controller, Get, HttpCode, HttpStatus } from '@nestjs/common';
import { ApiOkResponse, ApiTags } from '@nestjs/swagger';

import { HttpUser } from '@/common';
import { AllowChild } from '@/common/decorators/allow-child.decorator';

import { User } from '../user/models/user.model';

import { CategoryService } from './category.service';

@AllowChild()
@ApiTags('Category')
@Controller('category')
export class CategoryController {
    constructor(private readonly service: CategoryService) {}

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
