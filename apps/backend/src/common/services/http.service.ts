import { Injectable, Logger } from '@nestjs/common';
import { HttpService as AxiosService } from '@nestjs/axios';
import type { AxiosError, AxiosRequestConfig, Method } from 'axios';
import { firstValueFrom } from 'rxjs';

/**
 * Wraps @nestjs/axios with sensible production defaults:
 *
 * - 30s default timeout (configurable per-call)
 * - 1 retry on 5xx + network errors with 1s backoff
 * - Structured logging of retries via NestJS Logger
 * - Preserves original error message (no longer collapses to "Request error")
 *
 * Per-call usage for slow paths (e.g. Gemini image generation):
 *   await this.http.post(aiUrl, data, { timeout: 60000 });
 *
 * Issue: #7
 */

const DEFAULT_TIMEOUT_MS = parseInt(process.env.HTTP_TIMEOUT_MS ?? '30000', 10);
const DEFAULT_RETRY_COUNT = parseInt(process.env.HTTP_RETRY_COUNT ?? '1', 10);
const DEFAULT_RETRY_BACKOFF_MS = parseInt(
    process.env.HTTP_RETRY_BACKOFF_MS ?? '1000',
    10,
);

@Injectable()
export class HttpService {
    private readonly logger = new Logger(HttpService.name);

    constructor(private readonly http: AxiosService) {}

    get<T = unknown, D = unknown>(
        url: string,
        data?: D,
        options?: AxiosRequestConfig<D>,
    ) {
        return this.request<T, D>('GET', url, data, options);
    }

    post<T = unknown, D = unknown>(
        url: string,
        data?: D,
        options?: AxiosRequestConfig<D>,
    ) {
        return this.request<T, D>('POST', url, data, options);
    }

    private async request<T = unknown, D = unknown>(
        method: Method,
        url: string,
        data?: D,
        options?: AxiosRequestConfig<D>,
    ): Promise<T> {
        const config: AxiosRequestConfig = {
            timeout: DEFAULT_TIMEOUT_MS,
            ...options,
            method,
            url,
            data,
            params: data,
        };

        let lastError: unknown;
        for (let attempt = 0; attempt <= DEFAULT_RETRY_COUNT; attempt += 1) {
            try {
                // eslint-disable-next-line @typescript-eslint/no-unsafe-argument
                const response = await firstValueFrom(
                    this.http.request<T>(config),
                );

                if (response.status < 200 || response.status >= 300) {
                    throw new Error(
                        `HTTP ${response.status} ${response.statusText}`,
                    );
                }

                return response.data;
            } catch (error) {
                lastError = error;
                const axiosErr = error as AxiosError;
                const status = axiosErr.response?.status;
                const isRetryable =
                    status === undefined ||
                    (status >= 500 && status < 600) ||
                    axiosErr.code === 'ECONNABORTED' ||
                    axiosErr.code === 'ETIMEDOUT' ||
                    axiosErr.code === 'ECONNRESET';

                if (isRetryable && attempt < DEFAULT_RETRY_COUNT) {
                    this.logger.warn(
                        `${method} ${url} failed (${
                            status ?? axiosErr.code ?? 'unknown'
                        }); retrying in ${DEFAULT_RETRY_BACKOFF_MS}ms (${
                            attempt + 1
                        }/${DEFAULT_RETRY_COUNT})`,
                    );
                    await new Promise((resolve) =>
                        setTimeout(resolve, DEFAULT_RETRY_BACKOFF_MS),
                    );
                    continue;
                }

                this.logger.error(
                    `${method} ${url} failed: ${axiosErr.message ?? error}`,
                );
                throw error;
            }
        }

        // Unreachable, but TypeScript doesn't know
        throw lastError;
    }
}
