import { ApiProperty } from '@nestjs/swagger';
import { IsNotEmpty, IsString } from 'class-validator';

export class ChangeEmailRequest {
    @ApiProperty()
    @IsString()
    @IsNotEmpty()
    code: string;
}
