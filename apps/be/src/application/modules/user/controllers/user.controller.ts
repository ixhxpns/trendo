import {
    Body,
    Controller,
    Delete,
    Get,
    HttpCode,
    HttpStatus,
    Post,
    UploadedFile,
    UploadedFiles,
    UseInterceptors,
} from '@nestjs/common';
import { ApiOkResponse, ApiTags } from '@nestjs/swagger';
import {
    FileInterceptor,
    FileFieldsInterceptor,
} from '@nestjs/platform-express';

import { HttpUser, AllowUnauthorized } from '@/common';
import { AppConfigService } from '@/common/services/app-config.service';
import { multerOptions } from '@/common/multer.config';
// import { AllowChild } from '@/common/decorators/allow-child.decorator';
import { ProtectChild } from '@/common/decorators/protect-child.decorator';

import { User } from '../models/user.model';
import { UserService } from '../services/user.service';
import { UpdateUserDto } from '../dtos/update.user.dto';
import { ProfileChangeEmailDto } from '../dtos/change.email.dto';
import { ProfileChangePasswordRequestDto } from '../dtos/change-password.dto';

@ApiTags('Profile')
@Controller('profile')
export class UserController {
    constructor(
        private readonly service: UserService,
        private readonly config: AppConfigService,
    ) {}

    @Post('/common-upload-image')
    @AllowUnauthorized()
    @ApiOkResponse({ type: Body })
    @UseInterceptors(FileInterceptor('image', multerOptions))
    async uploadFile(@UploadedFile() file: Express.Multer.File) {
        return this.service.uploadFile(file);
    }

    @Get('/me')
    @ApiOkResponse({ type: User })
    @HttpCode(HttpStatus.OK)
    me(@HttpUser() user: User) {
        return this.service.getMe(user);
    }

    @Post('/update')
    @ApiOkResponse({ type: User })
    @HttpCode(HttpStatus.OK)
    @UseInterceptors(
        FileFieldsInterceptor(
            [
                { name: 'profileImage', maxCount: 1 },
                { name: 'fullHeightPhoto', maxCount: 1 },
            ],
            multerOptions,
        ),
    )
    async updateUser(
        @UploadedFiles()
        files: {
            profileImage?: Express.Multer.File[];
            fullHeightPhoto?: Express.Multer.File[];
        },
        @HttpUser() user: User,
        @Body() updateUserDto: UpdateUserDto,
    ): Promise<User> {
        return this.service.updateUser(user, updateUserDto, files);
    }

    @ProtectChild()
    @Post('/change-email')
    @ApiOkResponse({ type: User })
    @HttpCode(HttpStatus.OK)
    changeEmail(@HttpUser() user: User, @Body() dto: ProfileChangeEmailDto) {
        return this.service.changeEmail(user, dto.email);
    }

    @Post('/change-password')
    @ApiOkResponse({ type: User })
    @HttpCode(HttpStatus.OK)
    changePassword(
        @HttpUser() user: User,
        @Body() dto: ProfileChangePasswordRequestDto,
    ) {
        return this.service.changePassword(
            user,
            dto.oldPassword,
            dto.newPassword,
        );
    }

    @ProtectChild()
    @Delete('/me')
    @ApiOkResponse({ type: User })
    @HttpCode(HttpStatus.OK)
    async deleteSelf(@HttpUser() user: User): Promise<User> {
        return this.service.deleteUser(user.id);
    }
}
