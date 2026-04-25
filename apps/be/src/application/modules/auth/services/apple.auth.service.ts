import { Injectable, UnauthorizedException } from '@nestjs/common';
import { HttpService } from '@nestjs/axios';
import { lastValueFrom } from 'rxjs';

interface IAppleUserInfo {
    access_token: string;
    token_type: string;
    expires_in: number;
    refresh_token: string;
    id_token: string; // main token contain user encript apple email
}
interface IAppleVerifyData {
    clientId: string;
    clientSecret: string;
    code: string;
    grantType: string;
}
@Injectable()
export class AppleAuthService {
    constructor(private readonly http: HttpService) {}

    async verifyAuthCode(data: IAppleVerifyData): Promise<IAppleUserInfo> {
        try {
            const params = {
                client_id: data.clientId,
                client_secret: data.clientSecret,
                code: data.code,
                grant_type: data.grantType,
            };

            const response = await lastValueFrom(
                this.http.post('https://appleid.apple.com/auth/token', params, {
                    headers: {
                        ['Content-Type']: 'application/x-www-form-urlencoded',
                    },
                }),
            );

            return response.data;
        } catch (error) {
            console.error(
                'Apple API Error:',
                error.response?.data || error.message,
            );

            throw new UnauthorizedException(`${error.message || error}`);
        }
    }
}
