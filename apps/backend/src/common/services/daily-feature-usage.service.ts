import { Injectable } from '@nestjs/common';
import { InjectRepository } from '@nestjs/typeorm';
import { Repository } from 'typeorm';

import { DailyFeatureUsage } from '../models/daily-feature-usage.model';

const DEFAULT_DAILY_LIMIT = 1;

@Injectable()
export class DailyFeatureUsageService {
    async consumeQuota(userId: number, resource: string): Promise<boolean> {
        const usageDate = this.getUsageDate();
        let usage = await this.dailyFeatureUsageRepository.findOne({
            where: {
                user: { id: userId },
                resource,
                usageDate,
            },
            relations: {
                user: true,
            },
        });

        if (!usage) {
            usage = this.dailyFeatureUsageRepository.create({
                user: { id: userId },
                resource,
                usageDate,
                usedCount: 1,
            });
            await this.dailyFeatureUsageRepository.save(usage);

            return true;
        }

        if (usage.usedCount >= DEFAULT_DAILY_LIMIT) {
            return false;
        }

        usage.usedCount += 1;
        await this.dailyFeatureUsageRepository.save(usage);

        return true;
    }

    constructor(
        @InjectRepository(DailyFeatureUsage)
        private readonly dailyFeatureUsageRepository: Repository<DailyFeatureUsage>,
    ) {}

    private getUsageDate(date = new Date()): string {
        return date.toISOString().slice(0, 10);
    }
}
