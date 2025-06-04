import {
    IsEmail,
    IsEnum,
    IsNumberString,
    IsOptional,
    IsString,
    Length,
} from 'class-validator';

import { BodyShape } from '../enums/body.shape.enum';
import { StyleGoal } from '../enums/style-goal.enum';
import { Gender } from '../enums/gender.enum';
import {
    EyeColors,
    HairColors,
    SkinColors,
} from '../../color/enums/color-types.enum';

export class UpdateUserDto {
    @IsOptional()
    @IsEmail()
    email: string;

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
    @IsEnum(EyeColors)
    eyeColor?: EyeColors;

    @IsOptional()
    @IsEnum(SkinColors)
    skinColor?: SkinColors;

    @IsOptional()
    @IsEnum(HairColors)
    hairColor?: HairColors;

    @IsOptional()
    @IsEnum(StyleGoal)
    styleGoal?: StyleGoal;

    @IsOptional()
    @IsNumberString()
    birthDate?: number;

    @IsOptional()
    @IsString()
    profileImage?: string;
}
