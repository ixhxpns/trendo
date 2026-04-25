import {
    IsString,
    IsNotEmpty,
    IsArray,
    IsOptional,
    MaxLength,
} from 'class-validator';

export class CreateOutfitDto {
    @IsString()
    @IsNotEmpty()
    name: string;

    @IsOptional()
    @IsString()
    @MaxLength(255)
    image?: string;

    @IsArray()
    @IsNotEmpty()
    itemIds: number[];

    @IsOptional()
    occasionId?: number;
}
