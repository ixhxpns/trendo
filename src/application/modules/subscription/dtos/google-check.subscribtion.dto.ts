import { IsNotEmpty, IsString } from 'class-validator';

export class GoogleCheckSubscriptionDto {
    @IsString()
    @IsNotEmpty()
    token: string;
}
