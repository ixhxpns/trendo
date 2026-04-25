import type { ExecutionContext } from '@nestjs/common';
import { createParamDecorator } from '@nestjs/common';
import type { Request } from 'express';

/**
 * Get the current user from the request
 * @returns {MethodDecorator} Method decorator
 */
// eslint-disable-next-line @typescript-eslint/naming-convention
export const HttpUser = createParamDecorator(
    (data: unknown, ctx: ExecutionContext) => {
        const request = ctx.switchToHttp().getRequest<Request>();

        return request.user;
    },
);
