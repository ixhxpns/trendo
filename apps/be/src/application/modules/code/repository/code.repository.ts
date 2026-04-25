import { Repository } from 'typeorm';
import { Injectable } from '@nestjs/common';
import { InjectRepository } from '@nestjs/typeorm';
import { AmqpConnection } from '@golevelup/nestjs-rabbitmq';

import { RabbitExchanges } from '@/common';

import { Code } from '../models/code.model';
import type { CodeType } from '../enums';
import { RmqCodeEvents } from '../enums';
import type { User } from '../../user/models/user.model';

@Injectable()
export class CodeRepository {
    constructor(
        @InjectRepository(Code) public readonly repository: Repository<Code>,
        private readonly amqp: AmqpConnection,
    ) {}

    findOneByUser(email: string, value: string, type: CodeType): Promise<Code> {
        return this.repository.findOne({
            where: {
                user: { email },
                value,
                type,
                // expiresAt: MoreThan(new Date()),
            },
        });
    }

    findOneByCode(value: string, type: CodeType): Promise<Code> {
        return this.repository.findOne({
            where: {
                value,
                type,
                // expiresAt: MoreThan(new Date()),
            },
            relations: ['user'],
        });
    }

    async createAndSave(
        type: CodeType,
        user: User,
        isInfinite = false,
        metadata?: Record<string, unknown>,
    ): Promise<Code> {
        await this.repository.delete({ user: { id: user.id }, type });

        const code = this.repository.create({ type, user, metadata });

        if (isInfinite) {
            code.expiresAt = new Date('9999-12-31');
        }

        await this.repository.save(code);

        void this.amqp.publish(
            RabbitExchanges.EVENTS,
            RmqCodeEvents.Created,
            code,
        );

        return code;
    }
}
