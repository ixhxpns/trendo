import { SetMetadata } from '@nestjs/common';

export interface ILockOptions {
    global?: boolean; // Lock for all
    useRequestKey?: string;
}

export interface ILockValue extends ILockOptions {
    prefix: string;
}

export const LOCK_METADATA = 'lock';

/**
 * Lock decorator
 * @param {string} prefix prefix
 * @returns {MethodDecorator} Method decorator
 */
export function Lock(prefix: string, options?: ILockOptions): MethodDecorator {
    return SetMetadata(LOCK_METADATA, { prefix, ...options });
}
