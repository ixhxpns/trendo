import { ApiProperty } from '@nestjs/swagger';
import { Transform } from 'class-transformer';
import { IsEmail, IsOptional, MinLength } from 'class-validator';

import { Unique } from '@/common';
import { User } from '@/application/modules/user/models/user.model';

export class SignUpWithouPasswordRequest {
    @ApiProperty()
    @MinLength(2)
    fullName: string;

    @ApiProperty()
    @IsEmail()
    @Unique({ entity: User })
    @Transform(({ value }) => value.toLowerCase())
    email: string;

    @IsOptional()
    @ApiProperty()
    @MinLength(1)
    signupProvider: string;

    @IsOptional()
    @ApiProperty()
    verified: boolean;
}
