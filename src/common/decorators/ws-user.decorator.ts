import type { ExecutionContext } from '@nestjs/common';
import { createParamDecorator } from '@nestjs/common';

/**
 * Websocket User Decorator
 * @export
 * @function
 * @returns {ParameterDecorator}
 */
export function WsUser() {
    return createParamDecorator(
        (_data: unknown, ctx: ExecutionContext) =>
            ctx.switchToWs().getClient().user,
    )();
}
