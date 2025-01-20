import type { ExecutionContext } from '@nestjs/common';
import { Injectable } from '@nestjs/common';
import { Reflector } from '@nestjs/core';
import { AuthGuard as PassportAuthGuard } from '@nestjs/passport';
import type { Observable } from 'rxjs';

import { Strategies } from '@/application/modules/auth/enums';

import { ALLOW_UNAUTHENTICATED_METADATA } from '../decorators';

@Injectable()
export class AuthGuard extends PassportAuthGuard(Strategies.JWT) {
    constructor(private readonly reflector: Reflector) {
        super();
    }

    canActivate(
        context: ExecutionContext,
    ): boolean | Promise<boolean> | Observable<boolean> {
        if (context.getType() !== 'http') {
            return true;
        }

        if (
            this.reflector.get<boolean>(
                ALLOW_UNAUTHENTICATED_METADATA,
                context.getHandler(),
            )
        ) {
            return true;
        }

        return super.canActivate(context);
    }
}
