import { SetMetadata } from '@nestjs/common';

export const PROTECT_CHILD_KEY = 'protectChild';
// eslint-disable-next-line @typescript-eslint/naming-convention
export const ProtectChild = () => SetMetadata(PROTECT_CHILD_KEY, true);
