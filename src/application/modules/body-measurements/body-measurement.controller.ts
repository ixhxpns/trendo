import {
    Body,
    Controller,
    Get,
    HttpCode,
    HttpStatus,
    Post,
} from '@nestjs/common';
import { ApiOkResponse, ApiTags } from '@nestjs/swagger';

import { HttpUser } from '@/common';

import { User } from '../user/models/user.model';

import { BodyMeasurementService } from './body-measurement.service';
import { UpdateBodyMeasurementDto } from './dtos/update-body-measurement.dto';

@ApiTags('BodyMeasurement')
@Controller('body-measurement')
export class BodyMeasurementController {
    constructor(private readonly service: BodyMeasurementService) {}

    @Get()
    @ApiOkResponse({ type: Body })
    @HttpCode(HttpStatus.OK)
    getMeasurements(@HttpUser() user: User) {
        return this.service.getMeasurements(user);
    }

    @Post()
    @ApiOkResponse({ type: Body })
    @HttpCode(HttpStatus.OK)
    updateMeasurements(
        @Body() dto: UpdateBodyMeasurementDto,
        @HttpUser() user: User,
    ) {
        return this.service.updateMeasurements(dto, user);
    }
}
