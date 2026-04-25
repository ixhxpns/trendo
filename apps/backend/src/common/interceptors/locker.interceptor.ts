import type {
    CallHandler,
    ExecutionContext,
    NestInterceptor,
} from '@nestjs/common';
import { BadRequestException, Injectable } from '@nestjs/common';
import { Reflector } from '@nestjs/core';
import { catchError, tap } from 'rxjs';
import _ from 'lodash';

import type { ILockValue } from '../decorators/lock.decorator';
import { LOCK_METADATA } from '../decorators/lock.decorator';
import { LockService } from '../services/lock.service';

@Injectable()
export class LockerInterceptor implements NestInterceptor {
    constructor(
        private readonly reflector: Reflector,
        private readonly locker: LockService,
    ) {}

    async intercept(context: ExecutionContext, next: CallHandler) {
        const result = this.reflector.get<ILockValue>(
            LOCK_METADATA,
            context.getHandler(),
        );

        if (!result || !result.prefix) {
            return next.handle();
        }

        const request = context.switchToHttp().getRequest();

        let key = `${result.prefix}`;

        if (result.useRequestKey) {
            const requestKey = _.get(request, result.useRequestKey);

            if (!requestKey) {
                throw new BadRequestException(
                    'Request does not have key property',
                );
            }

            key = `${key}:${requestKey}`;
        }

        if (!result.global) {
            const userId = request.user?.id;

            if (!userId) {
                return next.handle();
            }

            key = `${key}:${userId}`;
        }

        const isAquired = await this.locker.acquireLockWithRetry(key);

        if (!isAquired) {
            throw new BadRequestException('Resource is locked');
        }

        return next.handle().pipe(
            tap(() => {
                void this.locker.releaseLock(key);
            }),
            catchError((error) => {
                void this.locker.releaseLock(key);

                throw error;
            }),
        );
    }
}
