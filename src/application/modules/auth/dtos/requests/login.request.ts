import { Transform } from 'class-transformer';
import { IsEmail, IsString } from 'class-validator';

export class LoginRequestDto {
    @IsEmail()
    @Transform(({ value }: { value: string }) =>
        value.toLowerCase().replace(/\s/g, ''),
    )
    email: string;

    @IsString()
    password: string;
}
