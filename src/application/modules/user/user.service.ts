import { AmqpConnection } from '@golevelup/nestjs-rabbitmq';
import { Injectable } from '@nestjs/common';

import { FileService } from '@/common/services/s3.service';

import { UserRepository } from './repository/user.repository';
import type { UpdateUserDto } from './dtos/update.user.dto';
import type { User } from './models/user.model';

@Injectable()
export class UserService {
    constructor(
        private readonly amqp: AmqpConnection,
        private readonly users: UserRepository,
        private readonly fileService: FileService,
    ) {}

    async updateUser(
        user: User,
        updateUserDto: UpdateUserDto,
        file?: Express.Multer.File,
    ): Promise<User> {
        if (file) {
            if (user.profileImage) {
                await this.fileService.deleteOldProfileImage(user.profileImage);
            }

            const profileImageUrl = await this.fileService.uploadImage(
                file,
                'profile',
                user.id,
            );

            updateUserDto.profileImage = profileImageUrl;
        }

        return this.users.updateUser(user.id, updateUserDto);
    }

    async deleteUser(userId: number): Promise<User> {
        return this.users.deleteUser(userId);
    }
}
