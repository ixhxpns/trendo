import { IsBoolean, IsEnum, IsNotEmpty, IsString } from 'class-validator';

import { Gender } from '@/application/modules/user/enums/gender.enum';

export class GoogleSignupRequest {
    @IsString()
    @IsNotEmpty()
    code: string;

    @IsBoolean()
    acceptedTermsAndConditions?: boolean = true;

    @IsEnum(Gender, { message: 'Invalid gender type' })
    gender?: string = 'both';
}
