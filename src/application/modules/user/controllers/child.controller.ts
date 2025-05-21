import {
    Body,
    Controller,
    Delete,
    Get,
    HttpCode,
    HttpStatus,
    Param,
    ParseIntPipe,
    Post,
} from '@nestjs/common';
import { ApiOkResponse, ApiTags } from '@nestjs/swagger';

import { HttpUser } from '@/common';

import { User } from '../models/user.model';
import { ChildService } from '../services/child.service';
import { CreateChildDto } from '../dtos/create.child.dto';
import { UpdateChildDto } from '../dtos/update.child.dto';

@ApiTags('Children')
@Controller('child')
export class ChildController {
    constructor(private readonly service: ChildService) {}

    @Post()
    @ApiOkResponse({ type: User })
    @HttpCode(HttpStatus.CREATED)
    createChild(
        @Body() createChildDto: CreateChildDto,
        @HttpUser() user: User,
    ) {
        return this.service.createChild(createChildDto, user);
    }

    @Post(':id/login')
    @ApiOkResponse({ type: User })
    @HttpCode(HttpStatus.OK)
    loginAsChild(
        @Param('id', ParseIntPipe) id: number,
        @HttpUser() user: User,
    ) {
        return this.service.loginASChild(id, user);
    }

    @Post(':id')
    @ApiOkResponse({ type: User })
    @HttpCode(HttpStatus.OK)
    updateChild(
        @Param('id', ParseIntPipe) id: number,
        @HttpUser() user: User,
        @Body() updateChildDto: UpdateChildDto,
    ) {
        return this.service.updateChild(id, user, updateChildDto);
    }

    @Get()
    @ApiOkResponse({ type: [User] })
    @HttpCode(HttpStatus.OK)
    getChildren(@HttpUser() user: User) {
        return this.service.getChilds(user);
    }

    @Get(':id')
    @ApiOkResponse({ type: User })
    @HttpCode(HttpStatus.OK)
    getChild(@Param('id', ParseIntPipe) id: number, @HttpUser() user: User) {
        return this.service.getChild(id, user);
    }

    @Delete(':id')
    @ApiOkResponse({ type: User })
    @HttpCode(HttpStatus.OK)
    deleteChild(@Param('id', ParseIntPipe) id: number, @HttpUser() user: User) {
        return this.service.deleteChild(id, user);
    }
}
