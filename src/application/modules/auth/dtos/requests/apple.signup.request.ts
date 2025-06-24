import { IsNotEmpty, IsString, IsOptional } from 'class-validator';

export class AppleSignupRequest {
    @IsString()
    @IsNotEmpty()
    code: string;

    @IsString()
    @IsOptional()
    firstName?: string = '';

    @IsString()
    @IsOptional()
    lastName?: string = '';

    @IsString()
    @IsOptional()
    email?: string = '';
}
