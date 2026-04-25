import { ApiProperty } from '@nestjs/swagger';
import { Transform } from 'class-transformer';
import { IsEmail, IsEnum, IsOptional, MinLength } from 'class-validator';

import { Unique } from '@/common';
import { User } from '@/application/modules/user/models/user.model';
import { Gender } from '@/application/modules/user/enums/gender.enum';

export class SignUpWithouPasswordRequest {
    @ApiProperty()
    @MinLength(2)
    firstName: string;

    @ApiProperty()
    @MinLength(2)
    lastName: string;

    @ApiProperty()
    @IsEnum(Gender, { message: 'Invalid gender type' })
    gender: string;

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
