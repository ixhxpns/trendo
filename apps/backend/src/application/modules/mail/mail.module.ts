import { MailerModule } from '@nestjs-modules/mailer';
import { Module } from '@nestjs/common';
import { BullBoardModule } from '@bull-board/nestjs';
import { BullModule, InjectQueue } from '@nestjs/bullmq';
import { BullMQAdapter } from '@bull-board/api/bullMQAdapter';
import { Queue } from 'bullmq';

import { AppConfigService } from '@/common/services/app-config.service';
import { CommonModule } from '@/common/common.module';

import { MailService } from './mail.service';
import { MailEvents } from './rabbits/mail.events';
import { MailProcessor } from './enums/mail.enum';
import { SendMailProcessor } from './processors/send-mail.processor';

@Module({
    imports: [
        MailerModule.forRootAsync({
            imports: [CommonModule],
            useFactory: (config: AppConfigService) => config.mailConfig,
            inject: [AppConfigService],
        }),
        BullModule.registerQueue({
            name: MailProcessor.SendMail,
            defaultJobOptions: {
                removeOnComplete: true,
                attempts: 5,
                backoff: { type: 'fixed', delay: 1000 * 60 },
            },
        }),
        BullBoardModule.forFeature({
            name: MailProcessor.SendMail,
            adapter: BullMQAdapter,
        }),
    ],
    providers: [MailService, MailEvents, SendMailProcessor],
})
export class MailModule {
    constructor(
        @InjectQueue(MailProcessor.SendMail)
        private readonly queue: Queue,
    ) {}
}
