/* eslint-disable unicorn/no-null */
import { Injectable, HttpException, HttpStatus } from '@nestjs/common';
import { lastValueFrom } from 'rxjs';
import { HttpService } from '@nestjs/axios';

import { AppConfigService } from '@/common/services/app-config.service';

import type {
    GetShoppingDto,
    IShoppingResponse,
} from './dtos/get.shopping.dto';

@Injectable()
export class ShoppingService {
    private readonly apiKey: string;

    private readonly endpoint: string;

    constructor(
        private readonly http: HttpService,
        private readonly config: AppConfigService,
    ) {
        this.apiKey = this.config.shoppingApiConfig.apiKey;
        this.endpoint = this.config.shoppingApiConfig.endpoint;
    }

    async getProducts(payload: GetShoppingDto): Promise<IShoppingResponse> {
        const resData = await this.getProductsByRapidApi(payload);

        // map and sort by empty Brand set to end list
        const res = (resData.data?.products ?? [])
            .map((item) => ({
                title: item?.product_title ?? null,
                photo: Array.isArray(item?.product_photos)
                    ? item.product_photos[0] ?? null
                    : null,
                brand: item?.product_attributes?.Brand ?? null,
                link: item?.offer?.offer_page_url ?? null,
                price: item?.offer?.price ?? null,
                oldPrice: item?.offer?.original_price ?? null,
            }))
            .sort((a, b) => {
                if (a.brand && !b.brand) {
                    return -1;
                }

                if (!a.brand && b.brand) {
                    return 1;
                }

                return 0;
            });

        return res;
    }

    private async getProductsByRapidApi(payload) {
        const params = {
            search: payload.search,
            country: payload?.country ?? 'de',
            limit: payload.limit,
        };

        let response;

        // eslint-disable-next-line max-len
        const host = `${this.endpoint}?q=${params.search}&country=${params.country}&language=en&page=1&limit=${params.limit}&sort_by=BEST_MATCH&product_condition=ANY&min_rating=ANY`;

        try {
            response = await lastValueFrom(
                this.http.get(host, {
                    headers: {
                        ['x-rapidapi-key']: this.apiKey,
                    },
                }),
            );
        } catch (error) {
            throw new HttpException(
                `Rapid API lookup failed: ${error.message || error}`,
                HttpStatus.BAD_GATEWAY,
            );
        }

        return response.data;
    }
}
