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
    UseGuards,
} from '@nestjs/common';
import { ApiOkResponse, ApiTags } from '@nestjs/swagger';

import { HttpUser } from '@/common';
import { SubscriptionCheck } from '@/common/decorators/subscription-check.decorator';
import { SubscriptionCheckGuard } from '@/common/guards/subscription-check.guard';
import { ProtectChild } from '@/common/decorators/protect-child.decorator';

import { User } from '../models/user.model';
import { ChildService } from '../services/child.service';
import { CreateChildDto } from '../dtos/create.child.dto';
import { UpdateChildDto } from '../dtos/update.child.dto';

@ProtectChild()
@ApiTags('Children')
@Controller('child')
@UseGuards(SubscriptionCheckGuard)
export class ChildController {
    constructor(private readonly service: ChildService) {}

    @Post()
    @SubscriptionCheck(['trendo_pro'])
    @ApiOkResponse({ type: User })
    @HttpCode(HttpStatus.CREATED)
    createChild(
        @Body() createChildDto: CreateChildDto,
        @HttpUser() user: User,
    ) {
        return this.service.createChild(createChildDto, user);
    }

    @Post(':id/login')
    @SubscriptionCheck(['trendo_pro'])
    @ApiOkResponse({ type: User })
    @HttpCode(HttpStatus.OK)
    loginAsChild(
        @Param('id', ParseIntPipe) id: number,
        @HttpUser() user: User,
    ) {
        return this.service.loginASChild(id, user);
    }

    @Post(':id')
    @SubscriptionCheck(['trendo_pro'])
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
    @SubscriptionCheck(['trendo_pro'])
    @ApiOkResponse({ type: [User] })
    @HttpCode(HttpStatus.OK)
    getChildren(@HttpUser() user: User) {
        return this.service.getChilds(user);
    }

    @Get(':id')
    @SubscriptionCheck(['trendo_pro'])
    @ApiOkResponse({ type: User })
    @HttpCode(HttpStatus.OK)
    getChild(@Param('id', ParseIntPipe) id: number, @HttpUser() user: User) {
        return this.service.getChild(id, user);
    }

    @Delete(':id')
    @SubscriptionCheck(['trendo_pro'])
    @ApiOkResponse({ type: User })
    @HttpCode(HttpStatus.OK)
    deleteChild(@Param('id', ParseIntPipe) id: number, @HttpUser() user: User) {
        return this.service.deleteChild(id, user);
    }
}
