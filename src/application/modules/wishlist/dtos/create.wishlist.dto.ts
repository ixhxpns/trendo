import { IsNotEmpty, IsOptional, IsString, MaxLength } from 'class-validator';

export class CreateWishlistDto {
    @IsString()
    @IsNotEmpty()
    @MaxLength(255)
    title: string;

    @IsOptional()
    @IsString()
    photo?: string | null;

    @IsOptional()
    @IsString()
    @MaxLength(255)
    brand?: string | null;

    @IsOptional()
    @IsString()
    link?: string | null;

    @IsOptional()
    @IsString()
    @MaxLength(50)
    price?: string | null;

    @IsOptional()
    @IsString()
    @MaxLength(50)
    oldPrice?: string | null;
}
