import { Injectable, UnauthorizedException } from '@nestjs/common';
import { HttpService } from '@nestjs/axios';
import { lastValueFrom } from 'rxjs';

interface IGoogleUserInfo {
    sub: string;
    name: string;
    given_name: string;
    family_name: string;
    picture: string;
    email: string;
    email_verified: boolean;
}

interface IGoogleVerifyData {
    clientId: string;
    clientSecret: string;
    code: string;
    grantType: string;
}
@Injectable()
export class GoogleAuthService {
    constructor(private readonly http: HttpService) {}

    async getAccessToken(data: IGoogleVerifyData) {
        try {
            const params = {
                client_id: data.clientId,
                client_secret: data.clientSecret,
                code: data.code,
                grant_type: data.grantType,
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

    async verifyAccessToken(accessToken: string): Promise<IGoogleUserInfo> {
        try {
            const response = await lastValueFrom(
                this.http.get('https://www.googleapis.com/oauth2/v3/userinfo', {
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

            throw new UnauthorizedException('Invalid Google access token');
        }
    }
}
