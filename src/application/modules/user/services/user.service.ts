import { AmqpConnection } from '@golevelup/nestjs-rabbitmq';
import { BadRequestException, Injectable } from '@nestjs/common';
import { compare } from 'bcrypt';
import { InjectRepository } from '@nestjs/typeorm';
import { Repository } from 'typeorm';
import { lastValueFrom } from 'rxjs';
import { HttpService } from '@nestjs/axios';

import { AppConfigService } from '@/common/services/app-config.service';
import { FileService } from '@/common/services/s3.service';
import { RabbitExchanges } from '@/common';

import type { CreateCodeRMQ } from '../../code/dtos/rmqs/create.rmq';
import { CodeType, RmqCodeRequests } from '../../code/enums';
import { UserRepository } from '../repository/user.repository';
import type { UpdateUserDto } from '../dtos/update.user.dto';
import type { User } from '../models/user.model';
import { Subscription } from '../../subscription/models/subscription.model';

@Injectable()
export class UserService {
    constructor(
        private readonly amqp: AmqpConnection,
        private readonly users: UserRepository,
        private readonly fileService: FileService,
        @InjectRepository(Subscription)
        private readonly subscriptions: Repository<Subscription>,
        private readonly http: HttpService,
        private readonly config: AppConfigService,
    ) {}

    async getMe(user: User): Promise<User> {
        // check and delete expired subscribtion
        if (user.subscription) {
            const now = new Date();
            const endDate = new Date(user.subscription.endDate);

            if (endDate < now) {
                const subscription = await this.subscriptions.findOne({
                    where: {
                        user: { id: user.id },
                    },
                });

                if (subscription) {
                    await this.subscriptions.remove(subscription);
                }
            }
        }
        //

        return this.users.findOneById(user.id);
    }

    async updateUser(
        user: User,
        updateUserDto: UpdateUserDto,
        files?: {
            profileImage?: Express.Multer.File[];
            fullHeightPhoto?: Express.Multer.File[];
        },
    ): Promise<User> {
        // PROFILE IMAGE
        if (files?.profileImage?.[0]) {
            if (user.profileImage) {
                await this.fileService.deleteOldImage(user.profileImage);
            }

            const profileImageUrl = await this.fileService.uploadImage512x512(
                files.profileImage[0],
                'profile',
                user.id,
            );
            updateUserDto.profileImage = profileImageUrl;
        }

        // FULL HEIGHT PHOTO
        if (files?.fullHeightPhoto?.[0]) {
            const fullHeightPhotoUrl =
                await this.fileService.uploadImage512x512(
                    files.fullHeightPhoto[0],
                    'profile',
                    user.id,
                );

            updateUserDto.fullHeightPhoto = fullHeightPhotoUrl;

            // remake with AI-app
            if (fullHeightPhotoUrl) {
                const data = {
                    user_image: fullHeightPhotoUrl,
                };
                const aiApiUrl = this.config.aiApiConfig.portretModelUrl;
                const response = await lastValueFrom(
                    this.http.post(aiApiUrl, data),
                );
                const upgradedUrlBase64 = response.data?.message?.final_url;

                if (upgradedUrlBase64) {
                    const upgradedUrl =
                        await this.fileService.uploadBase64Image(
                            // eslint-disable-next-line @typescript-eslint/no-unsafe-argument
                            upgradedUrlBase64,
                            'profile',
                            user.id,
                        );

                    updateUserDto.fullHeightPhoto = upgradedUrl;
                }
            }
            ////////////////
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

    /**
     * Change profile password
     * @param {User} user
     * @param {string} password
     * @returns {Promise<boolean>}
     */
    async changePassword(
        user: User,
        oldPassword: string,
        newPassword: string,
    ): Promise<boolean> {
        const isCompared = await compare(oldPassword, user.password);

        if (!isCompared) {
            throw new BadRequestException('Old password is not correct');
        }

        await this.users.repository.update(user.id, { password: newPassword });

        return true;
    }

    async deleteUser(userId: number): Promise<User> {
        return this.users.deleteUser(userId);
    }

    async uploadFile(file: Express.Multer.File) {
        if (!file) {
            throw new BadRequestException('Image file is required');
        }

        const url = await this.fileService.uploadImage(file, 'common', 0, true);

        return { urlImage: url };
    }
}
