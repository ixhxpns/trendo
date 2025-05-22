import { Module } from '@nestjs/common';
import { TypeOrmModule } from '@nestjs/typeorm';

import { User } from './models/user.model';
import { UserRequests } from './rabbits/user.requests';
import { UserRepository } from './repository/user.repository';
import { UserSubscriber } from './subscribers/user.subscriber';
import { UserController } from './controllers/user.controller';
import { UserService } from './services/user.service';
import { ChildController } from './controllers/child.controller';
import { ChildService } from './services/child.service';

@Module({
    imports: [TypeOrmModule.forFeature([User])],
    controllers: [UserController, ChildController],
    providers: [
        UserRepository,
        UserRequests,
        UserService,
        ChildService,
        UserSubscriber,
    ],
})
export class UserModule {}
