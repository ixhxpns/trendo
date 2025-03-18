import { Injectable, UnauthorizedException } from '@nestjs/common';
import { PassportStrategy } from '@nestjs/passport';
import { ExtractJwt, Strategy } from 'passport-jwt';
import { DataSource } from 'typeorm';

import { AppConfigService } from '@/common/services/app-config.service';

import { Strategies } from '../enums';
import type { IJwtAccessPayload } from '../interfaces/jwt-payload.interface';
import { User } from '../../user/models/user.model';

@Injectable()
export class JwtStrategy extends PassportStrategy(Strategy, Strategies.JWT) {
    constructor(
        private readonly config: AppConfigService,
        private readonly dataSources: DataSource,
    ) {
        super({
            jwtFromRequest: ExtractJwt.fromAuthHeaderAsBearerToken(),
            ignoreExpiration: false,
            secretOrKey: config.jwtConfig.secret,
        });
    }

    async validate(payload: IJwtAccessPayload) {
        // eslint-disable-next-line @typescript-eslint/naming-convention
        const { email, sub, type, efa } = payload;

        if (type !== 'access') {
            throw new UnauthorizedException();
        }

        const user = await this.dataSources.manager.findOne(User, {
            where: { email, id: sub },
        });

        //TODO: uncomment rhis in case of mandatory verification
        // if (!user || !user.verified) {
        //     throw new UnauthorizedException();
        // }
        if (!user) {
            throw new UnauthorizedException();
        }

        if (!efa && user.efaEnabled) {
            throw new UnauthorizedException();
        }

        return user;
    }
}
