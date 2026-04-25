import {
    Body,
    Controller,
    Get,
    HttpCode,
    HttpStatus,
    Param,
    Post,
} from '@nestjs/common';
import { ApiOkResponse, ApiTags } from '@nestjs/swagger';

import { ResponseFormat } from '@/common/interceptors';
import { AllowUnauthorized, HttpUser } from '@/common';

import type { LoginResponse } from '../auth/dtos';
import { User } from '../user/models/user.model';

import { CodeService } from './code.service';
import { ResetRequest, SignUpVerifyRequest } from './dtos';
import { LoginEmailRequest } from './dtos/requests/login-email.request';
import { ChangeEmailRequest } from './dtos/requests/change-email.request';
import { ChangePasswordRequest } from './dtos/requests/change-password.request';
import { CodeType } from './enums/code-type.enum';
import type { Code } from './models';

@ApiTags('Code')
@Controller('code')
export class CodeController {
    constructor(private readonly service: CodeService) {}

    @AllowUnauthorized()
    @Post('verify')
    @ApiOkResponse({ type: ResponseFormat })
    @HttpCode(HttpStatus.OK)
    async verify(@Body() dto: SignUpVerifyRequest): Promise<LoginResponse> {
        return this.service.verify(dto.code, dto.email);
    }

    @AllowUnauthorized()
    @Post('reset')
    @ApiOkResponse({ type: ResponseFormat })
    @HttpCode(HttpStatus.OK)
    async reset(@Body() dto: ResetRequest): Promise<boolean> {
        return this.service.reset(dto.code, dto.email, dto.password);
    }

    @AllowUnauthorized()
    @Post('email-login')
    @ApiOkResponse({ type: ResponseFormat })
    @HttpCode(HttpStatus.OK)
    async loginEmail(@Body() dto: LoginEmailRequest): Promise<LoginResponse> {
        return this.service.emailLogin(dto.code);
    }

    @Post('change-email')
    @ApiOkResponse({ type: ResponseFormat })
    @HttpCode(HttpStatus.OK)
    async changeEmail(
        @HttpUser() user: User,
        @Body() dto: ChangeEmailRequest,
    ): Promise<LoginResponse> {
        return this.service.changeEmail(user, dto.code);
    }

    @Post('change-password')
    @ApiOkResponse({ type: ResponseFormat })
    @HttpCode(HttpStatus.OK)
    async changePassword(
        @HttpUser() user: User,
        @Body() dto: ChangePasswordRequest,
    ): Promise<boolean> {
        return this.service.changePassword(user, dto.code);
    }

    @AllowUnauthorized()
    @Get('check/:type/:value')
    @ApiOkResponse({ type: ResponseFormat })
    @HttpCode(HttpStatus.OK)
    async public(
        @Param('type') type: CodeType,
        @Param('value') value: string,
    ): Promise<Code> {
        return this.service.verifyExisting(value, type);
    }
    // @Get('public')
    // @ApiOkResponse({ type: ResponseFormat })
    // @HttpCode(HttpStatus.OK)
    // async public(@HttpUser() user: User): Promise<Code[]> {
    //     return this.service.public(user);
    // }
}
