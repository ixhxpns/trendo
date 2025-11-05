import { Injectable, HttpException, HttpStatus } from '@nestjs/common';
import { firstValueFrom } from 'rxjs';
import { HttpService } from '@nestjs/axios';
import { InjectRedis } from '@nestjs-modules/ioredis';
import Redis from 'ioredis';

import { AppConfigService } from '@/common/services/app-config.service';

import type { User } from '../user/models/user.model';

import type { GetWeatherDto } from './dtos/get.weather.dto';

// interface IWeatherApiResponse {
//     location: { name: string };
//     forecast: {
//         forecastday: Array<{
//             date: string;
//             day: {
//                 maxtemp_c: number;
//                 mintemp_c: number;
//                 condition: { icon: string };
//             };
//         }>;
//     };
// }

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
        // lat: number,
        // lon: number,
        // user: User,
        // from?: number,
        // to?: number,
        dto: GetWeatherDto,
        user: User,
    ): Promise<{
        city: string;
        forecast: Array<{
            date: string;
            maxTemp: number;
            minTemp: number;
            icon: string;
            feelslike: number;
            humidity: number;
            windkph: number;
            conditions: string;
        }>;
    }> {
        const cacheKey = `user:${user.id}:weather`;
        // eslint-disable-next-line @typescript-eslint/no-unused-vars
        const cached = await this.redis.get(cacheKey);

        // for cache
        // let fullData: {
        //     city: string;
        //     forecast: Array<{
        //         date: string;
        //         maxTemp: number;
        //         minTemp: number;
        //         icon: string;
        //         feelslike: number;
        //         humidity: number;
        //         windkph: number;
        //         conditions: string;
        //     }>;
        // };
        const { lat, lon, from: fromMs, to: toMs } = dto;

        // for cache
        // if (cached) {
        //     fullData = JSON.parse(cached);
        // } else {
        //     fullData = await this.getForecastAndLocation(lat, lon);
        //     await this.redis.set(
        //         cacheKey,
        //         JSON.stringify(fullData),
        //         'EX',
        //         1800,
        //     );
        // }

        // for test or non cache
        const fullData = await this.getForecastAndLocation(lat, lon);
        // console.log('fullData here', fullData);

        // Calculate day indices based on timestamps
        const now = new Date();
        const todayMidnight = new Date(
            now.getFullYear(),
            now.getMonth(),
            now.getDate(),
        ).getTime();
        const oneDayMs = 24 * 60 * 60 * 1000;
        const maxIndex = fullData.forecast.length - 1;

        if (fromMs !== undefined && fromMs < todayMidnight) {
            throw new HttpException(
                '"from" timestamp must be at or after today\'s date',
                HttpStatus.BAD_REQUEST,
            );
        }

        if (toMs !== undefined && toMs < todayMidnight) {
            throw new HttpException(
                '"to" timestamp must be at or after today\'s date',
                HttpStatus.BAD_REQUEST,
            );
        }

        // compute start and raw end indices relative to today
        const startOffset =
            fromMs !== undefined
                ? Math.floor((fromMs - todayMidnight) / oneDayMs)
                : 0;
        const rawEndOffset =
            toMs !== undefined
                ? Math.floor((toMs - todayMidnight) / oneDayMs)
                : maxIndex;

        const startIndex = Math.max(0, Math.min(startOffset, maxIndex));

        // determine slice end index within available forecast
        const sliceEndIndex = Math.min(rawEndOffset, startIndex + maxIndex);
        const slice = fullData.forecast.slice(
            startIndex,
            Math.min(sliceEndIndex, maxIndex) + 1,
        );

        // if rawEndOffset exceeds available window, pad with last available day
        if (rawEndOffset > maxIndex) {
            const padCount = rawEndOffset - maxIndex;
            const lastDay = fullData.forecast[maxIndex];
            const newDate = new Date(lastDay.date);

            for (let i = 0; i < padCount; i++) {
                newDate.setDate(newDate.getDate() + 1);
                const date = newDate.toISOString().split('T')[0];
                slice.push({ ...lastDay, date });
            }
        }

        return {
            city: fullData.city,
            forecast: slice,
        };
    }

    private async getForecastAndLocation(
        lat: number,
        lon: number,
    ): Promise<{
        city: string;
        forecast: Array<{
            date: string;
            maxTemp: number;
            minTemp: number;
            icon: string;
            feelslike: number;
            humidity: number;
            windkph: number;
            conditions: string;
        }>;
    }> {
        const params = {
            key: this.apiKey,
            q: `${lat},${lon}`,
            days: 14,
        };

        let response;

        try {
            response = await firstValueFrom(
                this.http.get(this.endpoint, { params }),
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
            feelslike: f.hour[0].feelslike_c,
            humidity: f.day.avghumidity,
            windkph: f.day.maxwind_kph,
            conditions: f.day.condition.text,
        }));

        return { city, forecast };
    }
}
