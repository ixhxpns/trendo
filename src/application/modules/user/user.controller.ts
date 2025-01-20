import { Controller, Get, HttpCode, HttpStatus } from '@nestjs/common';
import { ApiOkResponse, ApiTags } from '@nestjs/swagger';

import { HttpUser } from '@/common';

import { User } from './models/user.model';
import { UserService } from './user.service';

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
}
