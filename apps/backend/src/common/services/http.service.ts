import { Injectable } from '@nestjs/common';
import { HttpService as AxiosService } from '@nestjs/axios';
import type { AxiosRequestConfig, Method } from 'axios';
import { firstValueFrom } from 'rxjs';

@Injectable()
export class HttpService {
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
            ...options,
            method,
            url,
            data,
            params: data,
        };

        try {
            // eslint-disable-next-line @typescript-eslint/no-unsafe-argument
            const response = await firstValueFrom(this.http.request<T>(config));

            if (response.status !== 200 && response.status !== 201) {
                throw new Error(response.statusText);
            }

            return response.data;
        } catch (error) {
            console.error(error);

            throw new Error('Request error');
        }
    }
}
