import { InjectQueue } from '@nestjs/bullmq';
import { Injectable } from '@nestjs/common';
import { Queue } from 'bullmq';

import { MailProcessor } from './enums/mail.enum';

@Injectable()
export class MailService {
    constructor(
        @InjectQueue(MailProcessor.SendMail)
        private readonly processQueue: Queue,
    ) {}

    async send(
        to: string,
        subject: string,
        template: string,
        context: Record<string, unknown>,
    ) {
        await this.processQueue.add(`${MailProcessor.SendMail}:${to}`, {
            to,
            subject,
            template,
            context,
        });
    }
}
