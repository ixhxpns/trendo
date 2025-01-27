import {
    IsEmail,
    IsEnum,
    IsInt,
    IsOptional,
    IsString,
    Length,
    Min,
} from 'class-validator';

import { BodyShape } from '../enums/body.shape.enum';

export class UpdateUserDto {
    @IsOptional()
    @IsString()
    @Length(1, 255)
    fullName?: string;

    @IsOptional()
    @IsString()
    username?: string;

    @IsOptional()
    @IsEmail()
    email?: string;

    @IsOptional()
    @IsString()
    @Length(1, 20)
    phone?: string;

    @IsOptional()
    @IsString()
    @Length(1, 20)
    language?: string;

    @IsOptional()
    @IsString()
    @Length(1, 20)
    currency?: string;

    @IsOptional()
    @IsEnum(BodyShape)
    bodyShape?: BodyShape;

    @IsOptional()
    @IsString()
    gender?: string;

    @IsOptional()
    @IsString()
    styleGoal?: string;

    @IsOptional()
    @IsInt()
    @Min(0)
    birthdate?: number;

    @IsOptional()
    @IsString()
    profileImage?: string;
}
