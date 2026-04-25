/* eslint-disable @typescript-eslint/no-unsafe-argument */

import {
    // BadRequestException,
    Injectable,
    NotFoundException,
    UnauthorizedException,
} from '@nestjs/common';
import { InjectRepository } from '@nestjs/typeorm';
// import type { SelectQueryBuilder } from 'typeorm';
import { Repository } from 'typeorm';
import { HttpService } from '@nestjs/axios';
import { lastValueFrom } from 'rxjs';
import { sign, decode } from 'jsonwebtoken';

import { AppConfigService } from '@/common/services/app-config.service';

import type { User } from '../user/models/user.model';

import { Subscription } from './models/subscription.model';
import type { CreateSubscriptionDto } from './dtos/create.subscription.dto';
import type { UpdateSubscriptionDto } from './dtos/update.subscription.dto';
import type { GoogleCheckSubscriptionDto } from './dtos/google-check.subscribtion.dto';
import type { AppleCheckSubscriptionDto } from './dtos/apple-check.subscribtion.dto';

@Injectable()
export class SubscriptionService {
    constructor(
        private readonly config: AppConfigService,
        private readonly http: HttpService,
        @InjectRepository(Subscription)
        private readonly subscriptionRepository: Repository<Subscription>,
    ) {}

    async checkGoogleUpdateDate(dto: GoogleCheckSubscriptionDto, user: User) {
        const payload = await this.getGoogleAccessToken();

        if (payload?.access_token) {
            const metaDataResponse = await this.getGoogleMetaDataSubscribtion(
                dto,
                payload.access_token,
            );

            // return metaDataResponse;
            // MOCK DATA for test
            // const metaDataResponse = {
            //     startTime: '2024-01-15T10:00:00Z',
            //     lineItems: [
            //         {
            //             productId: 'trendo_pro',
            //             expiryTime: '2025-08-20T10:00:00Z',
            //         },
            //     ],
            // };

            const originalPurchaseDate = metaDataResponse?.startTime;
            const expiresDate = metaDataResponse?.lineItems[0]?.expiryTime;
            const type = metaDataResponse?.lineItems[0]?.productId; // example now trendo_pro

            if (originalPurchaseDate && expiresDate) {
                const startDate = new Date(originalPurchaseDate);
                const endDate = new Date(expiresDate);

                let subscription = await this.subscriptionRepository.findOne({
                    where: { user: { id: user.id } },
                });

                if (!subscription) {
                    subscription = this.subscriptionRepository.create({
                        type,
                        startDate,
                        endDate,
                        description: 'google-subscription',
                        user: { id: user.id },
                    });
                } else {
                    subscription.startDate = startDate;
                    subscription.endDate = endDate;
                }

                const saved = await this.subscriptionRepository.save(
                    subscription,
                );

                const result = await this.subscriptionRepository.findOne({
                    where: { id: saved.id },
                    relations: ['user'],
                });

                return result;
            }
        }

        throw new UnauthorizedException('Google code is not verified');
    }

    async checkAppleUpdateDate(dto: AppleCheckSubscriptionDto, user: User) {
        const metaDataResponse = this.getAppleMetaDataSubscribtion(dto.token);

        const originalPurchaseDate =
            metaDataResponse?.payload?.originalPurchaseDate;
        const expiresDate = metaDataResponse?.payload?.expiresDate;
        const type = metaDataResponse?.payload?.productId; // example now trendo_pro

        if (originalPurchaseDate && expiresDate) {
            const startDate = new Date(originalPurchaseDate);
            const endDate = new Date(expiresDate);

            let subscription = await this.subscriptionRepository.findOne({
                where: { user: { id: user.id } },
            });

            if (!subscription) {
                subscription = this.subscriptionRepository.create({
                    type,
                    startDate,
                    endDate,
                    description: 'apple-subscription',
                    user: { id: user.id },
                });
            } else {
                subscription.startDate = startDate;
                subscription.endDate = endDate;
            }

            const saved = await this.subscriptionRepository.save(subscription);

            const result = await this.subscriptionRepository.findOne({
                where: { id: saved.id },
                relations: ['user'],
            });

            return result;
        }

        throw new UnauthorizedException(
            'Apple JWS token is invalid or missing required fields',
        );
    }

    async create(
        dto: CreateSubscriptionDto,
        user: User,
    ): Promise<Subscription> {
        const subscription = this.subscriptionRepository.create({
            ...dto,
            user: { id: user.id },
        });

        const savedSubscription = await this.subscriptionRepository.save(
            subscription,
        );

        return savedSubscription;
    }

    async update(
        id: number,
        dto: UpdateSubscriptionDto,
        user: User,
    ): Promise<Subscription> {
        const subscription = await this.subscriptionRepository.findOne({
            where: { id, user: { id: user.id } },
        });

        if (!subscription) {
            throw new NotFoundException('Subscription not found');
        }

        Object.assign(subscription, dto);

        const updatedSubscription = await this.subscriptionRepository.save(
            subscription,
        );

        return updatedSubscription;
    }

    async delete(id: number, user: User): Promise<void> {
        const subscription = await this.subscriptionRepository.findOne({
            where: { id, user: { id: user.id } },
        });

        if (!subscription) {
            throw new NotFoundException('Subscription not found');
        }

        await this.subscriptionRepository.remove(subscription);
    }

    private async getGoogleAccessToken() {
        try {
            const iat = Math.floor(Date.now() / 1000);
            const exp = iat + 3600;
            const payload = {
                iss: this.config.googleServiceAccountConfig.serviceEmail,
                scope: 'https://www.googleapis.com/auth/androidpublisher',
                aud: 'https://oauth2.googleapis.com/token',
                iat,
                exp,
            };

            // eslint-disable-next-line @typescript-eslint/no-unsafe-argument
            const jwtToken = sign(
                payload,
                this.config.googleServiceAccountConfig.privateKey,
                {
                    algorithm: 'RS256',
                },
            );

            const params = {
                grant_type: 'urn:ietf:params:oauth:grant-type:jwt-bearer',
                assertion: jwtToken,
            };

            const response = await lastValueFrom(
                this.http.post('https://oauth2.googleapis.com/token', params, {
                    headers: {
                        ['Content-Type']: 'application/x-www-form-urlencoded',
                    },
                }),
            );

            return response.data;
        } catch (error) {
            console.error(
                'Google API Error:',
                error.response?.data || error.message,
            );

            throw new UnauthorizedException('Invalid Google access token');
        }
    }

    private async getGoogleMetaDataSubscribtion(
        dto: GoogleCheckSubscriptionDto,
        accessToken: string,
    ) {
        // eslint-disable-next-line max-len
        const url = `https://androidpublisher.googleapis.com/androidpublisher/v3/applications/com.trendo.trendoapp/purchases/subscriptionsv2/tokens/${dto.token}`;

        try {
            const response = await lastValueFrom(
                this.http.get(url, {
                    headers: {
                        Authorization: `Bearer ${accessToken}`,
                    },
                }),
            );

            return response.data;
        } catch (error) {
            console.error(
                'Google API Error:',
                error.response?.data || error.message,
            );

            throw new UnauthorizedException('Invalid Google token');
        }
    }

    private getAppleMetaDataSubscribtion(jws: string) {
        const decoded = decode(jws, { complete: true }) as {
            header: unknown;
            // eslint-disable-next-line @typescript-eslint/no-explicit-any
            payload: any;
            signature: string;
        };

        return decoded;
    }

    // deprecated version !!!
    // private async getAppleMetaDataSubscribtion(dto: AppleCheckSubscriptionDto) {
    //     const params = {
    //         ['receipt-data']: dto.token,
    //         password: this.config.appleServiceAccountConfig.sharedSecret,
    //         ['exclude-old-transactions']: true,
    //     };

    //     try {
    //         const url = this.config.appleServiceAccountConfig.appleSandboxUrl;

    //         const response = await lastValueFrom(
    //             this.http.post(url, params, {
    //                 headers: {
    //                     ['Content-Type']: 'application/json',
    //                 },
    //             }),
    //         );

    //         return response.data;
    //     } catch (error) {
    //         console.error(
    //             'Apple API Error:',
    //             error.response?.data || error.message,
    //         );

    //         throw new UnauthorizedException('Invalid Apple token');
    //     }
    // }
}
