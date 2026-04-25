import { Injectable } from '@nestjs/common';
import type { JwtSignOptions } from '@nestjs/jwt';
import { JwtService as CoreJwtService } from '@nestjs/jwt';

import type { IJwtPayload } from '@/application/modules/auth/interfaces/jwt-payload.interface';
import { TokenType } from '@/application/modules/auth/enums';

import { AppConfigService } from './app-config.service';

@Injectable()
export class JwtService {
    constructor(
        private readonly jwtService: CoreJwtService,
        private readonly config: AppConfigService,
    ) {}

    sign(
        payload: string | Record<string, unknown>,
        options: JwtSignOptions = {},
    ): string {
        return this.jwtService.sign(payload, {
            secret: options.secret ?? this.config.jwtConfig.secret,
            expiresIn: options.expiresIn ?? this.config.jwtConfig.expiresIn,
        });
    }

    accessToken(payload: IJwtPayload): string {
        return this.sign({ ...payload, type: TokenType.ACCESS });
    }

    refreshToken(payload: IJwtPayload): string {
        return this.sign(
            { ...payload, type: TokenType.REFRESH },
            {
                expiresIn: this.config.jwtConfig.refreshExpiresIn,
            },
        );
    }

    verify<T extends Record<string, unknown> = Record<string, unknown>>(
        token: string,
    ): T {
        return this.jwtService.verify<T>(token, {
            secret: this.config.jwtConfig.secret,
        });
    }
}
