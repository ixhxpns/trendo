import { SetMetadata } from '@nestjs/common';

export const SUBSCRIPTION_TYPE_KEY = 'subscriptionType';
// eslint-disable-next-line @typescript-eslint/naming-convention
export const SubscriptionCheck = (types: string[] = []) =>
    SetMetadata(SUBSCRIPTION_TYPE_KEY, types);
