import { IsString, IsOptional, MaxLength } from 'class-validator';

export class CreateOutfitCheckDto {
    @IsOptional()
    @IsString()
    @MaxLength(255)
    image?: string;

    @IsString()
    generalFeedback: string;

    @IsString()
    style: string;

    @IsString()
    colorPattern: string;

    @IsString()
    clothesMatch: string;

    @IsString()
    tipsTricks: string;

    @IsOptional()
    occasionId?: number;
}
