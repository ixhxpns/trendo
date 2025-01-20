import { IsBoolean, IsNotEmpty, IsString } from 'class-validator';

export class GoogleSignupRequest {
    @IsString()
    @IsNotEmpty()
    accessToken: string;

    @IsBoolean()
    acceptedTermsAndConditions: string;
}
