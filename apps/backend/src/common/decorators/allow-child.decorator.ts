import { SetMetadata } from '@nestjs/common';

export const ALLOW_CHILD_KEY = 'allowChild';
// eslint-disable-next-line @typescript-eslint/naming-convention
export const AllowChild = () => SetMetadata(ALLOW_CHILD_KEY, true);
