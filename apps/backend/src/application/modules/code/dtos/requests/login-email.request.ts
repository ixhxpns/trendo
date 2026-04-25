import { ApiProperty } from '@nestjs/swagger';
import { Transform } from 'class-transformer';
import { IsEmail, IsNotEmpty, IsString } from 'class-validator';

export class LoginEmailRequest {
    @IsEmail()
    @Transform(({ value }: { value: string }) =>
        value.toLowerCase().replace(/\s/g, ''),
    )
    email: string;

    @ApiProperty()
    @IsString()
    @IsNotEmpty()
    code: string;
}
