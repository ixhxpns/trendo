import { IsNotEmpty, IsString } from 'class-validator';

export class AppleCheckSubscriptionDto {
    @IsString()
    @IsNotEmpty()
    token: string;
}
