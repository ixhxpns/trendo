import { IsEmail } from 'class-validator';

export class ProfileChangeEmailDto {
    @IsEmail()
    email: string;
}
