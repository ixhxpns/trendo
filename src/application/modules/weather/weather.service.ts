import { Injectable, HttpException, HttpStatus } from '@nestjs/common';
import { firstValueFrom } from 'rxjs';
import { HttpService } from '@nestjs/axios';
import { InjectRedis } from '@nestjs-modules/ioredis';
import Redis from 'ioredis';

import { AppConfigService } from '@/common/services/app-config.service';

import type { User } from '../user/models/user.model';

interface IWeatherApiResponse {
    location: { name: string };
    forecast: {
        forecastday: Array<{
            date: string;
            day: {
                maxtemp_c: number;
                mintemp_c: number;
                condition: { icon: string };
            };
        }>;
    };
}

@Injectable()
export class WeatherService {
    private readonly apiKey: string;

    private readonly endpoint: string;

    constructor(
        private readonly http: HttpService,
        private readonly config: AppConfigService,
        @InjectRedis() private readonly redis: Redis,
    ) {
        this.apiKey = this.config.weatherApiConfig.apiKey;
        this.endpoint = this.config.weatherApiConfig.endpoint;
    }

    async getForecast(
        lat: number,
        lon: number,
        user: User,
    ): Promise<{
        city: string;
        forecast: Array<{ maxtemp_c: number; mintemp_c: number; icon: string }>;
    }> {
        const cacheKey = `user:${user.id}:weather`;
        const cached = await this.redis.get(cacheKey);

        if (cached) {
            return JSON.parse(cached);
        }

        const results = await this.getForecastAndLocation(lat, lon);
        await this.redis.set(cacheKey, JSON.stringify(results), 'EX', 1800);

        return results;
    }

    private async getForecastAndLocation(
        lat: number,
        lon: number,
    ): Promise<{
        city: string;
        forecast: Array<{ maxtemp_c: number; mintemp_c: number; icon: string }>;
    }> {
        const params = {
            key: this.apiKey,
            q: `${lat},${lon}`,
            days: 14,
        };

        let response;

        try {
            response = await firstValueFrom(
                this.http.get<IWeatherApiResponse>(this.endpoint, { params }),
            );
        } catch (error) {
            throw new HttpException(
                `Weather API lookup failed: ${error.message || error}`,
                HttpStatus.BAD_GATEWAY,
            );
        }

        const data = response.data;
        const city = data.location?.name ?? 'Unknown';

        const forecast = (data.forecast?.forecastday ?? []).map((f) => ({
            date: f.date,
            maxTemp: Math.round(Number(f.day.maxtemp_c)),
            minTemp: Math.round(Number(f.day.mintemp_c)),
            icon: f.day.condition.icon,
        }));

        return { city, forecast };
    }
}
