import { IsString, MaxLength } from 'class-validator';

export class CreateInspirationDto {
    @IsString()
    @MaxLength(255)
    image: string;
}
