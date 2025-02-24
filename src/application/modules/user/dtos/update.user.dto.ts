import {
    IsEnum,
    IsNumberString,
    IsOptional,
    IsString,
    Length,
} from 'class-validator';

import { BodyShape } from '../enums/body.shape.enum';
import { StyleGoal } from '../enums/style-goal.enum';
import { Gender } from '../enums/gender.enum';
import { Brand } from '../enums/brand.type.enum';

export class UpdateUserDto {
    @IsOptional()
    @IsString()
    @Length(1, 255)
    fullName?: string;

    @IsOptional()
    @IsString()
    username?: string;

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
    @IsEnum(Gender)
    gender?: Gender;

    @IsOptional()
    @IsEnum(StyleGoal)
    styleGoal?: StyleGoal;

    @IsOptional()
    @IsEnum(Brand)
    brand?: Brand;

    @IsOptional()
    @IsNumberString()
    birthDate?: number;

    @IsOptional()
    @IsString()
    profileImage?: string;
}
