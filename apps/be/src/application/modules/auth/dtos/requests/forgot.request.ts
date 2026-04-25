import { Transform } from 'class-transformer';
import { IsEmail } from 'class-validator';

export class ForgotRequest {
    @IsEmail()
    @Transform(({ value }: { value: string }) =>
        value.toLowerCase().replace(/\s/g, ''),
    )
    email: string;
}
