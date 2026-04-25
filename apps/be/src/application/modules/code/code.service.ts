import { AmqpConnection } from '@golevelup/nestjs-rabbitmq';
import { Injectable, NotFoundException } from '@nestjs/common';

import { RabbitExchanges } from '@/common';
import { JwtService } from '@/common/services/jwt.service';

import { User } from '../user/models/user.model';
import { RmqUserRequests } from '../user/enums/rmqs.enum';
import type { LoginResponse } from '../auth/dtos';
import type { IJwtPayload } from '../auth/interfaces';

import { CodeType, RmqCodeEvents } from './enums';
import { CodeRepository } from './repository';
import type { Code } from './models';

@Injectable()
export class CodeService {
    constructor(
        private readonly amqp: AmqpConnection,
        private readonly codes: CodeRepository,
        private readonly jwt: JwtService,
    ) {}

    /**
     * verify existing code
     * @param {String} value - Code value
     * @param {CodeType} type - Code type
     * @returns {Promise<Code>}
     */
    async verifyExisting(value: string, type: CodeType): Promise<Code> {
        return this.codes.repository.findOne({
            where: {
                value,
                type,
            },
        });
    }

    /**
     * Return user's public codes
     * @param {User} user - User
     * @returns {Promise<Code[]>}
     */
    async public(user: User): Promise<Code[]> {
        return this.codes.repository.find({
            where: {
                user: { id: user.id },
            },
        });
    }

    /**
     * Verify sign up code
     * @param {String} code - Code
     * @param {String} email - Email
     * @returns {Promise<Boolean>}
     */
    async verify(code: string, email: string): Promise<LoginResponse> {
        const codeEntity = await this.codes.findOneByUser(
            email,
            code,
            CodeType.SignUp,
        );

        if (!codeEntity) {
            throw new NotFoundException('Code not found');
        }

        const user = await this.amqp.request<User | undefined>({
            exchange: RabbitExchanges.REQUESTS,
            routingKey: RmqUserRequests.Get,
            payload: { email },
        });

        if (!user) {
            throw new NotFoundException('User not found');
        }

        await this.codes.repository.delete(codeEntity.id);

        await this.amqp.request({
            exchange: RabbitExchanges.REQUESTS,
            routingKey: RmqUserRequests.Update,
            payload: {
                id: user.id,
                verified: true,
            },
        });

        void this.amqp.publish(
            RabbitExchanges.EVENTS,
            RmqCodeEvents.Verified,
            email,
        );

        const payload = codeEntity.metadata as IJwtPayload;

        await this.codes.repository.delete(codeEntity.id);

        const accessToken = this.jwt.accessToken(payload);
        const refreshToken = this.jwt.refreshToken(payload);

        return {
            accessToken,
            refreshToken,
        };
    }

    /**
     * Reset password
     * @param {String} code - Code
     * @param {String} email - Email
     * @param {String} password - Password
     * @returns {Promise<Boolean>}
     */
    async reset(
        code: string,
        email: string,
        password: string,
    ): Promise<boolean> {
        const codeEntity = await this.codes.findOneByUser(
            email,
            code,
            CodeType.Reset,
        );

        if (!codeEntity) {
            throw new NotFoundException('Code not found');
        }

        await this.amqp.request({
            exchange: RabbitExchanges.REQUESTS,
            routingKey: RmqUserRequests.Update,
            payload: {
                id: codeEntity.user.id,
                password,
            },
        });

        await this.codes.repository.delete(codeEntity.id);

        return true;
    }

    /**
     * Login email confirmation
     * @param {string} email - Email
     * @param {String} code - Code
     * @returns {Promise<Boolean>}
     */
    async emailLogin(code: string): Promise<LoginResponse> {
        const codeEntity = await this.codes.repository.findOne({
            where: { value: code, type: CodeType.EmailLogin },
        });

        if (!codeEntity) {
            throw new NotFoundException('Code not found');
        }

        const payload = codeEntity.metadata as IJwtPayload;

        await this.codes.repository.delete(codeEntity.id);

        const accessToken = this.jwt.accessToken(payload);
        const refreshToken = this.jwt.refreshToken(payload);

        return {
            accessToken,
            refreshToken,
        };
    }

    /**
     * Change user email
     * @param {User} user - User
     * @param {String} code - Code
     * @returns {Promise<Boolean>}
     */
    async changeEmail(user: User, code: string): Promise<LoginResponse> {
        const codeEntity = await this.codes.findOneByUser(
            user.email,
            code,
            CodeType.ChangeEmail,
        );

        if (!codeEntity || !codeEntity.metadata || !codeEntity.metadata.email) {
            throw new NotFoundException('Code not found');
        }

        await this.codes.repository.delete(codeEntity.id);
        await this.codes.repository.manager.update(User, user.id, {
            email: codeEntity.metadata.email as string,
        });

        const payload: IJwtPayload = {
            sub: user.id,
            email: codeEntity.metadata.email as string,
            efa: user.efaEnabled,
        };

        const accessToken = this.jwt.accessToken(payload);
        const refreshToken = this.jwt.refreshToken(payload);

        return {
            accessToken,
            refreshToken,
        };
    }

    /**
     * Change user password
     * @param {User} user - User
     * @param {String} code - Code
     * @returns {Promise<Boolean>}
     */
    async changePassword(user: User, code: string): Promise<boolean> {
        const codeEntity = await this.codes.findOneByUser(
            user.email,
            code,
            CodeType.ChangePassword,
        );

        if (
            !codeEntity ||
            !codeEntity.metadata ||
            !codeEntity.metadata.password
        ) {
            throw new NotFoundException('Code not found');
        }

        await this.codes.repository.delete(codeEntity.id);
        await this.codes.repository.manager.update(User, user.id, {
            password: codeEntity.metadata.password as string,
        });

        return true;
    }
}
