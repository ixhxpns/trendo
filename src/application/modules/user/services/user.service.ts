import { AmqpConnection } from '@golevelup/nestjs-rabbitmq';
import { Injectable } from '@nestjs/common';

import { FileService } from '@/common/services/s3.service';
import { RabbitExchanges } from '@/common';

import type { CreateCodeRMQ } from '../../code/dtos/rmqs/create.rmq';
import { CodeType, RmqCodeRequests } from '../../code/enums';
import { UserRepository } from '../repository/user.repository';
import type { UpdateUserDto } from '../dtos/update.user.dto';
import type { User } from '../models/user.model';

@Injectable()
export class UserService {
    constructor(
        private readonly amqp: AmqpConnection,
        private readonly users: UserRepository,
        private readonly fileService: FileService,
    ) {}

    async getMe(user: User): Promise<User> {
        return this.users.findOneById(user.id);
    }

    async updateUser(
        user: User,
        updateUserDto: UpdateUserDto,
        file?: Express.Multer.File,
    ): Promise<User> {
        if (file) {
            if (user.profileImage) {
                await this.fileService.deleteOldImage(user.profileImage);
            }

            const profileImageUrl = await this.fileService.uploadImage512x512(
                file,
                'profile',
                user.id,
            );

            updateUserDto.profileImage = profileImageUrl;
        }

        return this.users.updateUser(user.id, updateUserDto);
    }

    /**
     * Change profile email
     * @param {User} user
     * @param {string} email
     * @returns {Promise<boolean>}
     */
    async changeEmail(user: User, email: string): Promise<boolean> {
        const payload: CreateCodeRMQ = {
            user,
            type: CodeType.ChangeEmail,
            metadata: {
                email,
            },
        };

        await this.amqp.request({
            exchange: RabbitExchanges.REQUESTS,
            routingKey: RmqCodeRequests.Create,
            payload,
        });

        return true;
    }

    async deleteUser(userId: number): Promise<User> {
        return this.users.deleteUser(userId);
    }
}
