import { IsString, IsNotEmpty, IsArray, IsOptional } from 'class-validator';

export class CreateOutfitDto {
    @IsString()
    @IsNotEmpty()
    name: string;

    @IsArray()
    @IsNotEmpty()
    itemIds: number[];

    @IsOptional()
    occasionId?: number;
}
