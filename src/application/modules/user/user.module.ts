import { Module } from '@nestjs/common';
import { TypeOrmModule } from '@nestjs/typeorm';

import { User } from './models/user.model';
import { UserRequests } from './rabbits/user.requests';
import { UserRepository } from './repository/user.repository';
import { UserSubscriber } from './subscribers/user.subscriber';
import { UserController } from './user.controller';
import { UserService } from './user.service';

@Module({
    imports: [TypeOrmModule.forFeature([User])],
    controllers: [UserController],
    providers: [UserRepository, UserRequests, UserService, UserSubscriber],
})
export class UserModule {}
