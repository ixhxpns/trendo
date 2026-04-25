/* eslint-disable @typescript-eslint/no-unsafe-argument */

import type { CanActivate, ExecutionContext } from '@nestjs/common';
import {
    Injectable,
    ForbiddenException,
    NotFoundException,
} from '@nestjs/common';
import { Reflector } from '@nestjs/core';
import { Repository } from 'typeorm';
import { InjectRepository } from '@nestjs/typeorm';

import { Subscription } from '../../application/modules/subscription/models/subscription.model';
import { SUBSCRIPTION_TYPE_KEY } from '../decorators/subscription-check.decorator';

@Injectable()
export class SubscriptionCheckGuard implements CanActivate {
    constructor(
        private reflector: Reflector,
        @InjectRepository(Subscription)
        private readonly subscriptionRepository: Repository<Subscription>,
    ) {}

    async canActivate(context: ExecutionContext): Promise<boolean> {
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

        // check endData and delete if it expired
        if (endDate < now) {
            const subscription = await this.subscriptionRepository.findOne({
                where: {
                    user: { id: user.id },
                },
            });

            if (!subscription) {
                throw new NotFoundException('Subscription not found');
            }

            await this.subscriptionRepository.remove(subscription);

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
