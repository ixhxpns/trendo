import type { OnApplicationBootstrap } from '@nestjs/common';
import { Module } from '@nestjs/common';
import { InjectDataSource } from '@nestjs/typeorm';
import { DataSource } from 'typeorm';
import { AmqpConnection } from '@golevelup/nestjs-rabbitmq';

import { CommonModule, RabbitExchanges } from '@Common';

import { AuthModule } from './modules/auth/auth.module';
import { UserModule } from './modules/user/user.module';
import { User } from './modules/user/models/user.model';
import { RmqUserEvents } from './modules/user/enums/rmqs.enum';
import { PublicController } from './app.controller';
import { MailModule } from './modules/mail/mail.module';
import { CodeModule } from './modules/code/code.module';

@Module({
    imports: [
        // Modules:
        CommonModule,
        AuthModule,
        UserModule,
        MailModule,
        CodeModule,
    ],
    controllers: [PublicController],
    providers: [],
})
export class AppModule implements OnApplicationBootstrap {
    constructor(
        @InjectDataSource() private readonly dataSource: DataSource,
        private readonly amqp: AmqpConnection,
    ) {}

    onApplicationBootstrap() {
        return this.dataSource.transaction(async (manager) => {
            const count = await manager.count(User);

            if (count) {
                return;
            }

            const user = await manager.save(
                User,
                manager.create(User, {
                    name: 'admin',
                    lastName: 'admin',
                    email: 'admin@gmail.com',
                    password: 'admin123!',
                    efaEnabled: false,
                    verified: true,
                }),
            );

            void this.amqp.publish(
                RabbitExchanges.EVENTS,
                RmqUserEvents.Created,
                user,
            );
        });
    }
}
