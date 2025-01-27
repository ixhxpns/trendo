import {
    Body,
    Controller,
    Delete,
    Get,
    HttpCode,
    HttpStatus,
    Post,
    UploadedFile,
    UseInterceptors,
} from '@nestjs/common';
import { ApiOkResponse, ApiTags } from '@nestjs/swagger';
import { FileInterceptor } from '@nestjs/platform-express';

import { HttpUser } from '@/common';
import { AppConfigService } from '@/common/services/app-config.service';
import { multerOptions } from '@/common/multer.config';

import { User } from './models/user.model';
import { UserService } from './user.service';
import { UpdateUserDto } from './dtos/update.user.dto';

@ApiTags('Profile')
@Controller('profile')
export class UserController {
    constructor(
        private readonly service: UserService,
        private readonly config: AppConfigService,
    ) {}

    @Get('/me')
    @ApiOkResponse({ type: User })
    @HttpCode(HttpStatus.OK)
    me(@HttpUser() user: User) {
        return user;
    }

    @Post('/update')
    @ApiOkResponse({ type: User })
    @HttpCode(HttpStatus.OK)
    @UseInterceptors(FileInterceptor('profileImage', multerOptions))
    async updateUser(
        @UploadedFile() file: Express.Multer.File,
        @HttpUser() user: User,
        @Body() updateUserDto: UpdateUserDto,
    ): Promise<User> {
        return this.service.updateUser(user, updateUserDto, file);
    }

    @Delete('/me')
    @ApiOkResponse({ type: User })
    @HttpCode(HttpStatus.OK)
    async deleteSelf(@HttpUser() user: User): Promise<User> {
        return this.service.deleteUser(user.id);
    }
}
