import type { User } from '@/application/modules/user/models/user.model';

import type { CodeType } from '../../enums';

export class CreateCodeRMQ {
    type: CodeType;

    user: User;

    isInfinite?: boolean;

    metadata?: Record<string, unknown>;
}
