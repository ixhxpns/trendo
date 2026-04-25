import { Processor, WorkerHost } from '@nestjs/bullmq';
import type { Job } from 'bullmq';
import { MailerService } from '@nestjs-modules/mailer';

import { MailProcessor } from '../enums/mail.enum';

interface IEmailParameters {
    to: string;
    subject: string;
    template: string;
    context: Record<string, unknown>;
}
@Processor(MailProcessor.SendMail)
export class SendMailProcessor extends WorkerHost {
    constructor(private readonly mailer: MailerService) {
        super();
    }

    async process(job: Job<IEmailParameters>): Promise<void> {
        await this.sendMail(job.data);
    }

    async sendMail(payload: IEmailParameters): Promise<void> {
        const { to, subject, template, context } = payload;

        return this.mailer.sendMail({
            to,
            subject,
            template,
            context,
        });
    }
}
