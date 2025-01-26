import { AmqpConnection } from '@golevelup/nestjs-rabbitmq';
import { Injectable } from '@nestjs/common';

import { UserRepository } from './repository/user.repository';
import type { UpdateUserDto } from './dtos/update.user.dto';
import type { User } from './models/user.model';

@Injectable()
export class UserService {
    constructor(
        private readonly amqp: AmqpConnection,
        private readonly users: UserRepository,
    ) {}

    async updateUser(
        userId: number,
        updateUserDto: UpdateUserDto,
    ): Promise<User> {
        return this.users.updateUser(userId, updateUserDto);
    }

    async deleteUser(userId: number): Promise<User> {
        return this.users.deleteUser(userId);
    }
}
