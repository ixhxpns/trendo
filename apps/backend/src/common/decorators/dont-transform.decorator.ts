import { SetMetadata } from '@nestjs/common';

export const DONT_TRANSFORM_METADATA = 'dontTransform';

/**
 * Dont transform decorator
 * @returns {MethodDecorator} Method decorator
 */
export function DontTransform(): MethodDecorator {
    return SetMetadata(DONT_TRANSFORM_METADATA, true);
}
