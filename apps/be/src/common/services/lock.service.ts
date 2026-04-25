import { InjectRedis } from '@nestjs-modules/ioredis';
import { Injectable } from '@nestjs/common';
import { Redis } from 'ioredis';

@Injectable()
export class LockService {
    constructor(@InjectRedis() private readonly redis: Redis) {}

    async acquireLock(lockName: string, ttl = 5): Promise<boolean> {
        const lockKey = `lock:${lockName}`;

        // Using SET command with NX option for acquiring a lock
        const result = await this.redis.set(lockKey, 'locked', 'EX', ttl, 'NX');

        return result === 'OK';
    }

    async releaseLock(lockName: string): Promise<boolean> {
        const lockKey = `lock:${lockName}`;
        // Deleting the key to release the lock
        await this.redis.del(lockKey);

        return true;
    }

    async acquireLockWithRetry(
        lockName: string,
        ttl = 5,
        retryInterval = 100,
        maxRetries = 10,
    ): Promise<boolean> {
        let isAcquired = false;
        let retries = 0;

        while (!isAcquired && retries < maxRetries) {
            // eslint-disable-next-line no-await-in-loop
            isAcquired = await this.acquireLock(lockName, ttl);

            if (!isAcquired) {
                retries++;

                // eslint-disable-next-line no-await-in-loop
                await new Promise((resolve) =>
                    setTimeout(resolve, retryInterval * Math.pow(2, retries)),
                );
            }
        }

        return isAcquired;
    }
}
