import { SetMetadata } from '@nestjs/common';

export const ALLOW_UNAUTHENTICATED_METADATA = 'allowUnauthenticated';

/**
 * Allow unauthorized decorator
 * @returns {MethodDecorator} Method decorator
 */
export function AllowUnauthorized(): MethodDecorator {
    return SetMetadata(ALLOW_UNAUTHENTICATED_METADATA, true);
}
