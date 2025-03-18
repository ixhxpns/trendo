import { IsBoolean, IsEnum, IsNotEmpty, IsString } from 'class-validator';

import { Gender } from '@/application/modules/user/enums/gender.enum';

export class GoogleSignupRequest {
    @IsString()
    @IsNotEmpty()
    accessToken: string;

    @IsBoolean()
    acceptedTermsAndConditions: string;

    @IsEnum(Gender, { message: 'Invalid gender type' })
    gender: string;
}
