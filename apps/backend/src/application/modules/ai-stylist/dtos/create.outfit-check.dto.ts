import { IsString, IsOptional, MaxLength, IsObject } from 'class-validator';

export class CreateOutfitCheckDto {
    @IsOptional()
    @IsString()
    @MaxLength(255)
    image?: string;

    @IsOptional()
    @IsString()
    generalFeedback?: string;

    @IsOptional()
    @IsString()
    style?: string;

    @IsOptional()
    @IsString()
    colorPattern?: string;

    @IsOptional()
    @IsString()
    clothesMatch?: string;

    @IsOptional()
    @IsString()
    tipsTricks?: string;

    @IsOptional()
    occasionId?: number;

    @IsOptional()
    @IsObject()
    // eslint-disable-next-line @typescript-eslint/no-explicit-any
    aiStilystCheck?: string | any;
}
