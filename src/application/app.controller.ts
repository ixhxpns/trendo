import { Controller, Get, HttpCode, HttpStatus } from '@nestjs/common';
import { ApiOkResponse, ApiTags } from '@nestjs/swagger';

import { AllowUnauthorized } from '@/common';

@ApiTags('Public')
@Controller('public')
export class PublicController {
    @Get('time')
    @AllowUnauthorized()
    @ApiOkResponse({ type: Object })
    @HttpCode(HttpStatus.OK)
    time() {
        return new Date();
    }
}
