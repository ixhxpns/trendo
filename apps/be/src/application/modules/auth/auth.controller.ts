import { Body, Controller, HttpCode, HttpStatus, Post } from '@nestjs/common';
import { ApiOkResponse, ApiTags } from '@nestjs/swagger';

import { AllowUnauthorized } from '@/common';

import { LoginRequestDto } from './dtos/requests/login.request';
import { SignUpRequest } from './dtos/requests/signup.request';
import { LoginAlternateResponse, LoginResponse, RefreshResponse } from './dtos';
import { AuthService } from './auth.service';
import { RefreshRequest } from './dtos/requests/refresh.request';
import { GoogleSignupRequest } from './dtos/requests/google.signup.request';
import { AppleSignupRequest } from './dtos/requests/apple.signup.request';
import { ForgotRequest } from './dtos/requests/forgot.request';

@ApiTags('Auth')
@Controller('auth')
export class AuthController {
    constructor(private readonly service: AuthService) {}

    @AllowUnauthorized()
    @Post('login')
    @ApiOkResponse({ type: LoginResponse })
    @HttpCode(HttpStatus.OK)
    async login(@Body() dto: LoginRequestDto): Promise<LoginResponse> {
        return this.service.login(dto);
    }

    @AllowUnauthorized()
    @Post('signup')
    @ApiOkResponse({ type: LoginResponse })
    @HttpCode(HttpStatus.OK)
    async signup(@Body() dto: SignUpRequest): Promise<LoginResponse> {
        return this.service.signup(dto);
    }

    @AllowUnauthorized()
    @Post('refresh')
    @ApiOkResponse({ type: RefreshResponse })
    @HttpCode(HttpStatus.OK)
    async refresh(@Body() dto: RefreshRequest): Promise<RefreshResponse> {
        return this.service.refresh(dto.refreshToken);
    }

    @AllowUnauthorized()
    @Post('forgot')
    @ApiOkResponse({ type: Boolean })
    @HttpCode(HttpStatus.OK)
    async forgot(@Body() dto: ForgotRequest): Promise<boolean> {
        return this.service.forgot(dto.email);
    }

    @AllowUnauthorized()
    @Post('google')
    @ApiOkResponse({ type: LoginAlternateResponse })
    @HttpCode(HttpStatus.OK)
    async loginWithGoogle(
        @Body() body: GoogleSignupRequest,
    ): Promise<LoginAlternateResponse> {
        return this.service.loginWithGoogle(body);
    }

    @AllowUnauthorized()
    @Post('apple')
    @ApiOkResponse()
    @HttpCode(HttpStatus.OK)
    async loginWithApple(
        @Body() dto: AppleSignupRequest,
    ): Promise<LoginAlternateResponse> {
        return this.service.loginWithApple(dto);
    }
}
