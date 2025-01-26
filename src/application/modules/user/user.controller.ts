import {
    Body,
    Controller,
    Delete,
    Get,
    HttpCode,
    HttpStatus,
    Post,
} from '@nestjs/common';
import { ApiOkResponse, ApiTags } from '@nestjs/swagger';

import { HttpUser } from '@/common';

import { User } from './models/user.model';
import { UserService } from './user.service';
import { UpdateUserDto } from './dtos/update.user.dto';

@ApiTags('Profile')
@Controller('profile')
export class UserController {
    constructor(private readonly service: UserService) {}

    @Get('/me')
    @ApiOkResponse({ type: User })
    @HttpCode(HttpStatus.OK)
    me(@HttpUser() user: User) {
        return user;
    }

    @Post('/update')
    @ApiOkResponse({ type: User })
    @HttpCode(HttpStatus.OK)
    async updateUser(
        @HttpUser() user: User,
        @Body() updateUserDto: UpdateUserDto,
    ): Promise<User> {
        return this.service.updateUser(user.id, updateUserDto);
    }

    @Delete('/me')
    @ApiOkResponse({ type: User })
    @HttpCode(HttpStatus.OK)
    async deleteSelf(@HttpUser() user: User): Promise<User> {
        return this.service.deleteUser(user.id);
    }
}
