import type { ExecutionContext } from '@nestjs/common';
import { Injectable, UnauthorizedException } from '@nestjs/common';
import { Reflector } from '@nestjs/core';
import { AuthGuard as PassportAuthGuard } from '@nestjs/passport';
import type { Observable } from 'rxjs';

import { Strategies } from '@/application/modules/auth/enums';

import { ALLOW_UNAUTHENTICATED_METADATA } from '../decorators';
// import { ALLOW_CHILD_KEY } from '../decorators/allow-child.decorator';
import { PROTECT_CHILD_KEY } from '../decorators/protect-child.decorator';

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

    // eslint-disable-next-line @typescript-eslint/no-explicit-any
    handleRequest(err: any, user: any, info: any, context: ExecutionContext) {
        if (err || !user) {
            throw err || new UnauthorizedException();
        }

        // Check if user is child and route is allowed for children
        if (user.isChild) {
            const isProtectChild = this.reflector.getAllAndOverride<boolean>(
                PROTECT_CHILD_KEY,
                [context.getHandler(), context.getClass()],
            );

            /////// remake to isProtectChild
            // const isAllowedForChild = this.reflector.getAllAndOverride<boolean>(
            //     ALLOW_CHILD_KEY,
            //     [context.getHandler(), context.getClass()],
            // );

            // if (!isAllowedForChild) {
            //     throw new UnauthorizedException(
            //         'Access denied for child account',
            //     );
            // }
            ////////

            if (isProtectChild) {
                throw new UnauthorizedException(
                    'Access denied for child account',
                );
            }
        }

        return user;
    }
}
