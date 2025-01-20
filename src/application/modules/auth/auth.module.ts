import { Module } from '@nestjs/common';

import { AuthController } from './auth.controller';
import { JwtStrategy } from './strategies';
import { AuthService } from './auth.service';
import { GoogleAuthService } from './services/google.auth.service';

@Module({
    providers: [JwtStrategy, AuthService, GoogleAuthService],
    controllers: [AuthController],
})
export class AuthModule {}
