import { AmqpConnection } from '@golevelup/nestjs-rabbitmq';
import {
    BadRequestException,
    Injectable,
    NotFoundException,
    UnauthorizedException,
} from '@nestjs/common';
import { sign, decode } from 'jsonwebtoken';

import { JwtService } from '@/common/services/jwt.service';
import { compare, RabbitExchanges } from '@/common';
import { AppConfigService } from '@/common/services/app-config.service';

import type { User } from '../user/models/user.model';
import { RmqUserRequests } from '../user/enums/rmqs.enum';
import { SignupProviders } from '../user/enums/signup.providers.enum';

import type { IJwtPayload } from './interfaces';
import type { LoginRequestDto, LoginResponse, SignUpRequest } from './dtos';
import { GoogleAuthService } from './services/google.auth.service';
import { AppleAuthService } from './services/apple.auth.service';
import { RmqAuthEvents } from './enums';
import type { GoogleSignupRequest } from './dtos/requests/google.signup.request';
import type { AppleSignupRequest } from './dtos/requests/apple.signup.request';

@Injectable()
export class AuthService {
    constructor(
        private readonly amqp: AmqpConnection,
        private readonly jwtService: JwtService,
        private readonly googleAuthService: GoogleAuthService,
        private readonly appleAuthService: AppleAuthService,
        private readonly config: AppConfigService,
    ) {}

    /**
     * Perform signup
     * @param {SignUpRequest} dto - The user's credentials.
     * @returns {Promise<LoginResponse>}
     */
    async signup(dto: SignUpRequest): Promise<LoginResponse> {
        if (!dto.acceptedTermsAndConditions) {
            throw new BadRequestException(
                'We can register user only with accepted of Terms & Conditions',
            );
        }

        dto.signupProvider = SignupProviders.Local;

        const user = await this.amqp.request<User>({
            exchange: RabbitExchanges.REQUESTS,
            routingKey: RmqUserRequests.Create,
            payload: { ...dto },
        });
        //TODO: uncomment this in case of mandatory verification and delete everything before from //-- to //--
        //return true;
        //--
        const payload: IJwtPayload = {
            sub: user.id,
            email: user.email,
            efa: user.efaEnabled,
        };
        const accessToken = this.jwtService.accessToken(payload);
        const refreshToken = this.jwtService.refreshToken(payload);

        return {
            accessToken,
            refreshToken,
        };
        //--
    }

    /**
     * Perform login
     * @param {String} email - User email
     * @param password - User password
     * @returns {Promise<LoginResponse>}
     */
    async login(dto: LoginRequestDto): Promise<LoginResponse> {
        const user = await this.amqp.request<User>({
            exchange: RabbitExchanges.REQUESTS,
            routingKey: RmqUserRequests.Get,
            payload: { email: dto.email },
        });

        if (!user) {
            throw new UnauthorizedException('Incorrect E-Mail or password');
        }

        if (!compare(dto.password, user.password)) {
            throw new UnauthorizedException('Incorrect E-Mail or password');
        }
        //TODO: uncomment this in case of mandatory verification
        // if (!user.verified) {
        //     throw new UnauthorizedException('User not verified');
        // }

        const payload: IJwtPayload = {
            sub: user.id,
            email: user.email,
            efa: user.efaEnabled,
        };

        //TODO: uncomment this in case of mandatory EFAverification
        // if (user.efaEnabled) {
        //     const request: CreateCodeRMQ = {
        //         type: CodeType.EmailLogin,
        //         user,
        //         metadata: payload,
        //     };

        //     await this.amqp.request({
        //         exchange: RabbitExchanges.REQUESTS,
        //         routingKey: RmqCodeRequests.Create,
        //         payload: request,
        //     });

        //     throw new UnauthorizedException('Email confirmation required');
        // }

        const accessToken = this.jwtService.accessToken(payload);
        const refreshToken = this.jwtService.refreshToken(payload);

        return {
            accessToken,
            refreshToken,
        };
    }

    /**
     * Perform forgot password
     * @param {String} email - User email
     * @returns {Promise<boolean>}
     */
    async forgot(email: string): Promise<boolean> {
        const user = await this.amqp.request<User>({
            exchange: RabbitExchanges.REQUESTS,
            routingKey: RmqUserRequests.Get,
            payload: { email },
        });

        if (!user) {
            throw new NotFoundException('User not found');
        }

        void this.amqp.publish(
            RabbitExchanges.EVENTS,
            RmqAuthEvents.Forgot,
            user,
        );

        return true;
    }

    /**
     * Get accessToken using refreshToken
     */
    async refresh(refreshToken: string): Promise<{ accessToken: string }> {
        try {
            const payload = this.jwtService.verify(refreshToken);

            const user = await this.amqp.request<User>({
                exchange: RabbitExchanges.REQUESTS,
                routingKey: RmqUserRequests.Get,
                payload: { id: payload.sub },
            });

            if (!user) {
                throw new UnauthorizedException('Invalid user');
            }

            const newAccessToken = this.jwtService.accessToken({
                sub: user.id,
                email: user.email,
                efa: user.efaEnabled,
            });

            return { accessToken: newAccessToken };
        } catch {
            throw new UnauthorizedException('Invalid or expired refresh token');
        }
    }

    async loginWithGoogle(dto: GoogleSignupRequest) {
        let isNewUser = false;

        if (!dto.acceptedTermsAndConditions) {
            throw new BadRequestException(
                'We can register user only with accepted of Terms & Conditions',
            );
        }

        const payload = await this.googleAuthService.getAccessToken({
            clientId: this.config.googleOAuthConfig.clientId,
            clientSecret: this.config.googleOAuthConfig.secret,
            code: dto.code,
            grantType: 'authorization_code',
        });

        // const payload = await this.googleAuthService.getAccessToken(dto.code);

        if (payload?.access_token) {
            const responseData = await this.googleAuthService.verifyAccessToken(
                // eslint-disable-next-line @typescript-eslint/no-unsafe-argument
                payload.access_token,
            );
            // eslint-disable-next-line @typescript-eslint/naming-convention
            const { email, given_name, family_name, email_verified } =
                responseData;
            const gender = dto.gender;

            if (!email_verified) {
                throw new UnauthorizedException('Google email is not verified');
            }

            let user = await this.amqp.request<User>({
                exchange: RabbitExchanges.REQUESTS,
                routingKey: RmqUserRequests.Get,
                payload: { email },
            });

            if (!user) {
                isNewUser = true;
                user = await this.amqp.request<User>({
                    exchange: RabbitExchanges.REQUESTS,
                    routingKey: RmqUserRequests.CreateWithoutPassword,
                    payload: {
                        email,
                        firstName: `${given_name || ''}`,
                        lastName: `${family_name || ''}`,
                        gender,
                        signupProvider: SignupProviders.Google,
                        verified: true,
                    },
                });
            }

            const localPayload: IJwtPayload = {
                sub: user.id,
                email: user.email,
                efa: user.efaEnabled,
            };
            const accessToken = this.jwtService.accessToken(localPayload);
            const refreshToken = this.jwtService.refreshToken(localPayload);

            return {
                accessToken,
                refreshToken,
                isNewUser,
            };
        }

        throw new UnauthorizedException('Google code is not verified');
    }

    async loginWithApple(dto: AppleSignupRequest) {
        let isNewUser = false;
        const payload = await this.appleAuthService.verifyAuthCode({
            clientId: this.config.appleAuthConfig.clientId,
            clientSecret: this.generateAppleClientSecret(),
            code: dto.code,
            grantType: 'authorization_code',
        });

        // eslint-disable-next-line @typescript-eslint/naming-convention
        const { id_token } = payload;

        if (!id_token) {
            throw new UnauthorizedException('Apple Auth is not verified');
        } else {
            // get email from id_token
            // eslint-disable-next-line @typescript-eslint/no-explicit-any
            const decoded: any = decode(id_token);

            let user = await this.amqp.request<User>({
                exchange: RabbitExchanges.REQUESTS,
                routingKey: RmqUserRequests.Get,
                payload: { email: decoded?.email },
            });

            if (!user) {
                isNewUser = true;
                user = await this.amqp.request<User>({
                    exchange: RabbitExchanges.REQUESTS,
                    routingKey: RmqUserRequests.CreateWithoutPassword,
                    payload: {
                        email: decoded?.email,
                        firstName: `${dto.firstName || ''}`,
                        lastName: `${dto.lastName || ''}`,
                        gender: 'both',
                        signupProvider: SignupProviders.Apple,
                        verified: true,
                    },
                });
            }

            const localPayload: IJwtPayload = {
                sub: user.id,
                email: user.email,
                efa: user.efaEnabled,
            };
            const accessToken = this.jwtService.accessToken(localPayload);
            const refreshToken = this.jwtService.refreshToken(localPayload);

            return { accessToken, refreshToken, isNewUser };
        }
    }

    private generateAppleClientSecret() {
        const now = Math.floor(Date.now() / 1000);
        const payload = {
            iss: this.config.appleAuthConfig.teamId,
            iat: now,
            exp: now + 60 * 60 * 24, // 1 day
            aud: 'https://appleid.apple.com',
            sub: this.config.appleAuthConfig.clientId,
        };

        return sign(
            payload,
            this.config.appleAuthConfig.privateKey.replace(/\\n/g, '\n'),
            {
                algorithm: 'ES256',
                keyid: this.config.appleAuthConfig.keyId,
            },
        );
    }
}
