import type { FindOneOptions } from 'typeorm';
import { Repository } from 'typeorm';
import { Injectable } from '@nestjs/common';
import { InjectRepository } from '@nestjs/typeorm';
import { AmqpConnection } from '@golevelup/nestjs-rabbitmq';

import { RabbitExchanges } from '@/common';

import { User } from '../models/user.model';
import { RmqUserEvents } from '../enums/rmqs.enum';
import type { SignUpRequest } from '../../auth/dtos';
import type { SignUpWithouPasswordRequest } from '../../auth/dtos/requests/signup.without.password.request';
import type { UpdateUserDto } from '../dtos/update.user.dto';

@Injectable()
export class UserRepository {
    constructor(
        @InjectRepository(User)
        public readonly repository: Repository<User>,
        private readonly amqp: AmqpConnection,
    ) {}

    findOneById(id: number): Promise<User> {
        return this.findOne({ where: { id } });
    }

    findOneByEmail(email: string): Promise<User> {
        return this.findOne({ where: { email } });
    }

    findOne(options?: FindOneOptions<User>): Promise<User> {
        return this.repository.findOne(options);
    }

    findAll(): Promise<User[]> {
        return this.repository.find();
    }

    async updateUser(
        userId: number,
        updateUserDto: UpdateUserDto,
    ): Promise<User> {
        const user = await this.findOneById(userId);

        if (!user) {
            throw new Error(`User with id ${userId} not found`);
        }

        Object.assign(user, updateUserDto);

        if (updateUserDto.birthDate) {
            user.birthDate = new Date(Number(updateUserDto.birthDate));
        }

        if (updateUserDto.lifestyle && Array.isArray(updateUserDto.lifestyle)) {
            user.lifestyle = updateUserDto.lifestyle.join(',');
        }

        return this.repository.save(user);
    }

    async deleteUser(userId: number): Promise<User> {
        const user = await this.findOneById(userId);

        if (!user) {
            throw new Error(`User with id ${userId} not found`);
        }

        return this.repository.remove(user);
    }

    async createAndSave(options: SignUpRequest): Promise<User> {
        const {
            firstName,
            lastName,
            gender,
            height,
            email,
            password,
            signupProvider,
        } = options;

        const user = this.repository.create({
            firstName,
            lastName,
            email,
            gender,
            height,
            password,
            signupProvider,
        });
        await this.repository.save(user);

        void this.amqp.publish(
            RabbitExchanges.EVENTS,
            RmqUserEvents.Created,
            user,
        );

        return user;
    }

    async save(user: User): Promise<User> {
        return this.repository.save(user);
    }

    async createAndSaveWithouPassword(
        options: SignUpWithouPasswordRequest,
    ): Promise<User> {
        // eslint-disable-next-line @typescript-eslint/naming-convention
        const { firstName, lastName, gender, email, signupProvider, verified } =
            options;

        const user = this.repository.create({
            firstName,
            lastName,
            gender,
            email,
            signupProvider,
            verified,
        });
        await this.repository.save(user);

        void this.amqp.publish(
            RabbitExchanges.EVENTS,
            RmqUserEvents.Created,
            user,
        );

        return user;
    }
}
