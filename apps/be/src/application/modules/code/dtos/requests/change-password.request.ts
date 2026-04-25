import { ApiProperty } from '@nestjs/swagger';
import { IsNotEmpty, IsString } from 'class-validator';

export class ChangePasswordRequest {
    @ApiProperty()
    @IsString()
    @IsNotEmpty()
    code: string;
}
