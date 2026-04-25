import type { CallHandler, ExecutionContext } from '@nestjs/common';
import { ClassSerializerInterceptor, Injectable } from '@nestjs/common';

@Injectable()
export class HttpSerializerInterceptor extends ClassSerializerInterceptor {
    intercept(context: ExecutionContext, next: CallHandler) {
        const type = context.getType<'http' | 'rmq'>();

        if (type === 'http') {
            return super.intercept(context, next);
        }

        return next.handle();
    }
}
