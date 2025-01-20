import { AmqpConnection } from '@golevelup/nestjs-rabbitmq';
import { Injectable } from '@nestjs/common';

import { UserRepository } from './repository/user.repository';

@Injectable()
export class UserService {
    constructor(
        private readonly amqp: AmqpConnection,
        private readonly users: UserRepository,
    ) {}
}
