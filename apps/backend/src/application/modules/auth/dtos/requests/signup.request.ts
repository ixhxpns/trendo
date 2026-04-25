import { ApiProperty } from '@nestjs/swagger';
import { Transform } from 'class-transformer';
import {
    IsBoolean,
    IsEmail,
    IsEnum,
    IsNotEmpty,
    IsOptional,
    Matches,
    MinLength,
} from 'class-validator';

import { Match, Unique } from '@/common';
import { User } from '@/application/modules/user/models/user.model';
import { Gender } from '@/application/modules/user/enums/gender.enum';

export class SignUpRequest {
    @ApiProperty()
    @IsOptional()
    @MinLength(2)
    firstName: string;

    @ApiProperty()
    @IsOptional()
    @MinLength(2)
    lastName: string;

    @ApiProperty()
    @IsEnum(Gender, { message: 'Invalid gender type' })
    gender: string;

    @ApiProperty()
    @IsOptional()
    height: string;

    @ApiProperty()
    @IsBoolean()
    acceptedTermsAndConditions: string;

    @ApiProperty()
    @IsEmail()
    @Unique({ entity: User })
    @Transform(({ value }) => value.toLowerCase())
    email: string;

    @IsOptional()
    @ApiProperty()
    @MinLength(1)
    signupProvider: string;

    @ApiProperty()
    @IsNotEmpty()
    @Matches(
        // eslint-disable-next-line no-useless-escape
        /^(?=.*[A-Z])(?=.*\d)(?=.*[!"#$%&'()*+,./:;<=>?@[\\\]^_{|}\-])(?=.*[A-Za-z]).{8,}$/,
        {
            message:
                'Password must be at least 8 characters long, contain at least one uppercase letter, one number, and one special character',
        },
    )
    password: string;

    @ApiProperty()
    @MinLength(6)
    @Match('password')
    confirmPassword: string;
}
