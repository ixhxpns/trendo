import type { Repository } from 'typeorm';

import type { DailyFeatureUsage } from '../models/daily-feature-usage.model';

import { DailyFeatureUsageService } from './daily-feature-usage.service';

jest.mock('../models/daily-feature-usage.model', () => ({
    DailyFeatureUsage: class DailyFeatureUsage {},
}));

describe('DailyFeatureUsageService', () => {
    let service: DailyFeatureUsageService;
    let repository: jest.Mocked<Repository<DailyFeatureUsage>>;

    beforeEach(() => {
        repository = {
            findOne: jest.fn(),
            create: jest.fn(),
            save: jest.fn(),
        } as unknown as jest.Mocked<Repository<DailyFeatureUsage>>;
        service = new DailyFeatureUsageService(repository);
    });

    it('allows the first daily usage and persists it', async () => {
        const usage = {
            user: { id: 1 },
            resource: 'premium_ai_daily',
            usageDate: '2026-05-04',
            usedCount: 1,
        } as unknown as DailyFeatureUsage;
        repository.findOne.mockResolvedValue(
            undefined as unknown as DailyFeatureUsage,
        );
        repository.create.mockReturnValue(usage);
        repository.save.mockResolvedValue(usage);

        await expect(service.consumeQuota(1, 'premium_ai_daily')).resolves.toBe(
            true,
        );
        expect(
            (repository.create as jest.Mock).mock.calls.length,
        ).toBeGreaterThan(0);
        expect((repository.save as jest.Mock).mock.calls[0][0]).toBe(usage);
    });

    it('rejects the second usage on the same day', async () => {
        repository.findOne.mockResolvedValue({
            user: { id: 1 },
            resource: 'premium_ai_daily',
            usageDate: '2026-05-04',
            usedCount: 1,
        } as unknown as DailyFeatureUsage);

        await expect(service.consumeQuota(1, 'premium_ai_daily')).resolves.toBe(
            false,
        );
        expect((repository.save as jest.Mock).mock.calls.length).toBe(0);
    });

    it('increments usage when quota remains', async () => {
        const usage = {
            user: { id: 1 },
            resource: 'premium_ai_daily',
            usageDate: '2026-05-04',
            usedCount: 0,
        } as unknown as DailyFeatureUsage;
        repository.findOne.mockResolvedValue(usage);
        repository.save.mockResolvedValue({
            ...usage,
            usedCount: 1,
        } as unknown as DailyFeatureUsage);

        await expect(service.consumeQuota(1, 'premium_ai_daily')).resolves.toBe(
            true,
        );
        expect((repository.save as jest.Mock).mock.calls[0][0]).toEqual({
            ...usage,
            usedCount: 1,
        });
    });
});
