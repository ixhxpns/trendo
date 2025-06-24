/* eslint-disable @typescript-eslint/no-unsafe-argument */
import type { CanActivate, ExecutionContext } from '@nestjs/common';
import { Injectable, ForbiddenException } from '@nestjs/common';
import { Reflector } from '@nestjs/core';

import { SUBSCRIPTION_TYPE_KEY } from '../decorators/subscription-check.decorator';

@Injectable()
export class SubscriptionCheckGuard implements CanActivate {
    constructor(private reflector: Reflector) {}

    canActivate(context: ExecutionContext): boolean {
        const allowedTypes = this.reflector.getAllAndOverride<string[]>(
            SUBSCRIPTION_TYPE_KEY,
            [context.getHandler(), context.getClass()],
        );

        // If decorator is not set - allow access
        if (!allowedTypes || allowedTypes.length === 0) {
            return true;
        }

        const request = context.switchToHttp().getRequest();
        const user = request.user;

        if (!user || !user.subscription) {
            throw new ForbiddenException('No active subscription');
        }

        const now = new Date();
        const endDate = new Date(user.subscription.endDate);

        if (endDate < now) {
            throw new ForbiddenException('Subscription has expired');
        }

        const userType = user.subscription.type;

        if (!allowedTypes.includes(userType)) {
            throw new ForbiddenException(
                `Subscription type '${userType}' does not grant access to this resource`,
            );
        }

        return true;
    }
}
