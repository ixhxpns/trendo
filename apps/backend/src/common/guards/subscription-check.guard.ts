/* eslint-disable @typescript-eslint/no-unsafe-argument */

import type { CanActivate, ExecutionContext } from '@nestjs/common';
import { Injectable, ForbiddenException } from '@nestjs/common';
import { Reflector } from '@nestjs/core';
import { Repository } from 'typeorm';
import { InjectRepository } from '@nestjs/typeorm';

import { Subscription } from '../../application/modules/subscription/models/subscription.model';
import { SUBSCRIPTION_TYPE_KEY } from '../decorators/subscription-check.decorator';
import { DailyFeatureUsageService } from '../services/daily-feature-usage.service';

const PREMIUM_AI_DAILY_RESOURCE = 'premium_ai_daily';

@Injectable()
export class SubscriptionCheckGuard implements CanActivate {
    constructor(
        private reflector: Reflector,
        private readonly dailyFeatureUsageService: DailyFeatureUsageService,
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
            return this.handleQuota(user?.id);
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

            if (subscription) {
                await this.subscriptionRepository.remove(subscription);
            }

            return this.handleQuota(user.id);
        }

        const userType = user.subscription.type;

        if (!allowedTypes.includes(userType)) {
            return this.handleQuota(user.id);
        }

        return true;
    }

    private async handleQuota(userId?: number): Promise<boolean> {
        if (!userId) {
            throw new ForbiddenException({
                code: 'SUBSCRIPTION_REQUIRED',
                message: 'An active Trendo Pro subscription is required.',
            });
        }

        const hasConsumedQuota =
            await this.dailyFeatureUsageService.consumeQuota(
                userId,
                PREMIUM_AI_DAILY_RESOURCE,
            );

        if (!hasConsumedQuota) {
            throw new ForbiddenException({
                code: 'FREE_TIER_LIMIT_REACHED',
                message:
                    'Your free premium AI request for today has already been used.',
            });
        }

        return true;
    }
}
