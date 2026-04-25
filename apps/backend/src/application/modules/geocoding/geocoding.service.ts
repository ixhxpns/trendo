import { Injectable, HttpException, HttpStatus } from '@nestjs/common';
import { firstValueFrom } from 'rxjs';
import { HttpService } from '@nestjs/axios';
import { InjectRedis } from '@nestjs-modules/ioredis';
import Redis from 'ioredis';

import { AppConfigService } from '@/common/services/app-config.service';

import type { User } from '../user/models/user.model';

interface IBigDataCloudResponse {
    city?: string;
}

@Injectable()
export class GeocodingService {
    private readonly apiKey: string;

    private readonly endpoint: string;

    constructor(
        private readonly http: HttpService,
        private readonly config: AppConfigService,
        @InjectRedis() private readonly redis: Redis,
    ) {
        this.apiKey = this.config.bigDataCloudGeoApiConfig.apiKey;
        this.endpoint = this.config.bigDataCloudGeoApiConfig.endpoint;
    }

    async getCity(
        lat: number,
        lon: number,
        user: User,
    ): Promise<string | null> {
        const cacheKey = `user:${user.id}:city`;
        const cached = await this.redis.get(cacheKey);

        if (cached) {
            return JSON.parse(cached);
        }

        const results = await this.getFreshCityFromCoordinates(lat, lon);
        await this.redis.set(cacheKey, JSON.stringify(results), 'EX', 1800);

        return results;
    }

    /**
     * Reverse-geocodes latitude/longitude via BigDataCloud’s City API.
     * @param lat Latitude in decimal degrees
     * @param lon Longitude in decimal degrees
     * @returns The city name, or null if not found.
     */
    async getFreshCityFromCoordinates(
        lat: number,
        lon: number,
    ): Promise<string | null> {
        const params = {
            latitude: lat.toString(),
            longitude: lon.toString(),
            localityLanguage: 'en',
            key: this.apiKey,
        };

        let response;

        try {
            const req$ = this.http.get<IBigDataCloudResponse>(this.endpoint, {
                params,
            });
            response = await firstValueFrom(req$);
        } catch (error) {
            throw new HttpException(
                `Geocoding lookup failed: ${error.message || error}`,
                HttpStatus.BAD_GATEWAY,
            );
        }

        const data = response.data;

        return data.city;
    }
}
