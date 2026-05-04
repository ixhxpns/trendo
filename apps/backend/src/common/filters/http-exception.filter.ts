import type { ArgumentsHost, ExceptionFilter } from '@nestjs/common';
import { Catch, HttpException } from '@nestjs/common';
import type { Response } from 'express';
import { isArray, get } from 'lodash';

import { ResponseFormat } from '../interceptors';

@Catch(HttpException)
export class HttpExceptionFilter implements ExceptionFilter {
    catch(exception: HttpException, host: ArgumentsHost) {
        const ctx = host.switchToHttp();
        const expResponse = ctx.getResponse<Response>();
        const errResponse = exception.getResponse();
        let message: string | Record<K, V> = exception.message;
        const structuredError =
            typeof errResponse === 'object' &&
            !isArray(get(errResponse, 'message')) &&
            typeof get(errResponse, 'code') === 'string' &&
            typeof get(errResponse, 'message') === 'string'
                ? errResponse
                : undefined;

        // Ignore health route
        if (ctx.getRequest().url === '/health') {
            return expResponse
                .status(exception.getStatus())
                .json(
                    new ResponseFormat(
                        true,
                        exception.getStatus(),
                        errResponse,
                    ),
                );
        }

        const isValidationError =
            typeof errResponse === 'object' &&
            isArray(get(errResponse, 'message'));

        if (isValidationError) {
            message = get(errResponse, 'message');
        }

        if (structuredError) {
            message = structuredError;
        } else if (!isValidationError && typeof message === 'string') {
            message = message.charAt(0).toUpperCase() + message.slice(1);
        }

        expResponse
            .status(exception.getStatus())
            .json(new ResponseFormat(true, exception.getStatus(), message));
    }
}
