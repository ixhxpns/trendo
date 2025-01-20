import type {
    CallHandler,
    ExecutionContext,
    NestInterceptor,
} from '@nestjs/common';
import { Injectable } from '@nestjs/common';
import { Reflector } from '@nestjs/core';
import { ApiProperty } from '@nestjs/swagger';
import type { Response } from 'express';
import type { Observable } from 'rxjs';
import { map } from 'rxjs';

import { DONT_TRANSFORM_METADATA } from '../decorators/dont-transform.decorator';

/**
 * Response DTO
 * @export
 * @class ResponseDTO
 */
export class ResponseFormat {
    constructor(isError: boolean, status: number, data: unknown) {
        this.isError = isError;
        this.status = status;
        this.data = data;
    }

    @ApiProperty({ type: 'boolean' })
    isError: boolean;

    @ApiProperty({ type: 'number' })
    status: number;

    @ApiProperty()
    data: unknown;

    toJson(): string {
        return JSON.stringify(this);
    }
}

@Injectable()
export class HttpResponseInterceptor<T>
    implements NestInterceptor<T, ResponseFormat | unknown>
{
    constructor(private readonly reflector: Reflector) {}

    intercept(
        context: ExecutionContext,
        next: CallHandler,
    ): Observable<ResponseFormat | unknown> {
        const type = context.getType<'http' | 'rmq'>();

        if (type === 'rmq') {
            return next.handle();
        }

        const httpArgumentHost = context.switchToHttp();
        const response = httpArgumentHost.getResponse<Response>();

        return next.handle().pipe(
            map((data: unknown) => {
                if (data instanceof ResponseFormat) {
                    return data;
                }

                if (
                    this.reflector.get<boolean>(
                        DONT_TRANSFORM_METADATA,
                        context.getHandler(),
                    )
                ) {
                    return data;
                }

                return new ResponseFormat(false, response.statusCode, data);
            }),
        );
    }
}
