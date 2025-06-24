import {
    // BadRequestException,
    Injectable,
    NotFoundException,
} from '@nestjs/common';
import { InjectRepository } from '@nestjs/typeorm';
// import type { SelectQueryBuilder } from 'typeorm';
import { Repository } from 'typeorm';

import type { User } from '../user/models/user.model';

import { Subscription } from './models/subscription.model';
import type { CreateSubscriptionDto } from './dtos/create.subscription.dto';
import type { UpdateSubscriptionDto } from './dtos/update.subscription.dto';

@Injectable()
export class SubscriptionService {
    constructor(
        @InjectRepository(Subscription)
        private readonly subscriptionRepository: Repository<Subscription>,
    ) {}

    async create(
        dto: CreateSubscriptionDto,
        user: User,
    ): Promise<Subscription> {
        const subscription = this.subscriptionRepository.create({
            ...dto,
            user: { id: user.id },
        });

        const savedSubscription = await this.subscriptionRepository.save(
            subscription,
        );

        return savedSubscription;
    }

    async update(
        id: number,
        dto: UpdateSubscriptionDto,
        user: User,
    ): Promise<Subscription> {
        const subscription = await this.subscriptionRepository.findOne({
            where: { id, user: { id: user.id } },
        });

        if (!subscription) {
            throw new NotFoundException('Subscription not found');
        }

        Object.assign(subscription, dto);

        const updatedSubscription = await this.subscriptionRepository.save(
            subscription,
        );

        return updatedSubscription;
    }

    async delete(id: number, user: User): Promise<void> {
        const subscription = await this.subscriptionRepository.findOne({
            where: { id, user: { id: user.id } },
        });

        if (!subscription) {
            throw new NotFoundException('Subscription not found');
        }

        await this.subscriptionRepository.remove(subscription);
    }
}
