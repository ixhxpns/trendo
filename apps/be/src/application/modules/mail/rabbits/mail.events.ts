import { RabbitSubscribe } from '@golevelup/nestjs-rabbitmq';
import { BadRequestException, Injectable } from '@nestjs/common';

import { RabbitExchanges } from '@/common';
import { AppConfigService } from '@/common/services/app-config.service';

import { MailService } from '../mail.service';
import { CodeType, RmqCodeEvents } from '../../code/enums';
import { RmqMailQueues } from '../enums/rmqs.enum';
import { Code } from '../../code/models';
import { Subjects } from '../enums/subjects.enum';

@Injectable()
export class MailEvents {
    constructor(
        private readonly service: MailService,
        private readonly config: AppConfigService,
    ) {}

    @RabbitSubscribe({
        exchange: RabbitExchanges.EVENTS,
        routingKey: RmqCodeEvents.Created,
        queue: RmqMailQueues.Send,
        queueOptions: {
            arguments: { ['x-queue-type']: 'quorum', ['x-delivery-limit']: 3 },
        },
    })
    async sendMail(payload: Code): Promise<void> {
        await this.service.send(
            payload.user.email,
            this.getSubjectName(payload),
            this.getTemplateName(payload),
            this.getMetadata(payload),
        );
    }

    private getSubjectName({ type }: Code): string {
        switch (type) {
            case CodeType.SignUp:
                return Subjects.VerifyEmail;

            case CodeType.Reset:
                return Subjects.ForgotPassword;

            case CodeType.ChangeEmail:
                return Subjects.ChangeEmail;

            case CodeType.ChangePassword:
                return Subjects.ChangePassword;

            case CodeType.EmailLogin:
                return Subjects.EmailLogin;

            default:
                throw new BadRequestException('Invalid code type');
        }
    }

    private getTemplateName({ type }: Code): string {
        switch (type) {
            case CodeType.SignUp:
                return 'verify-email';

            case CodeType.Reset:
                return 'forgot';

            case CodeType.ChangeEmail:
                return 'change-email';

            case CodeType.ChangePassword:
                return 'change-password';

            case CodeType.EmailLogin:
                return 'efa';

            default:
                throw new BadRequestException('Invalid code type');
        }
    }

    getMetadata(payload: Code): Record<string, unknown> {
        const frontDomain = this.config.appConfig.front;

        const params: Record<string, unknown> = {
            user: payload.user,
            code: payload.value,
            host: frontDomain,
        };

        return { ...params, metadata: payload.metadata };
    }
}
