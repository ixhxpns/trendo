import { ApiProperty } from '@nestjs/swagger';
import { MinLength } from 'class-validator';

import { Match } from '@/common';

export class ProfileChangePasswordRequestDto {
    @ApiProperty()
    @MinLength(6)
    oldPassword: string;

    @ApiProperty()
    @MinLength(6)
    newPassword: string;

    @ApiProperty()
    @MinLength(6)
    @Match('newPassword')
    confirmPassword: string;
}
