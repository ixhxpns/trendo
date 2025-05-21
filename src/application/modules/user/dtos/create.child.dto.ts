import { IsString, Length, IsEnum, IsInt } from 'class-validator';

import {
    EyeColors,
    SkinColors,
    HairColors,
} from '../../color/enums/color-types.enum';
import { Gender } from '../enums/gender.enum';

export class CreateChildDto {
    @IsString()
    @Length(1, 255)
    firstName?: string;

    @IsEnum(Gender)
    gender?: Gender;

    @IsEnum(EyeColors)
    eyeColor?: EyeColors;

    @IsEnum(SkinColors)
    skinColor?: SkinColors;

    @IsEnum(HairColors)
    hairColor?: HairColors;

    @IsInt()
    age: number;
}
