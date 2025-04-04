import { EyeColors, SkinColors, HairColors } from '../enums/color-types.enum';

const endpoint = process.env.AWS_ENDPOINT ?? 'http://localhost:9000';
const bucket = process.env.AWS_BUCKET ?? 'my-bucket';

export const colorOptions = {
    eyes: [
        {
            name: EyeColors.Blue,
            imageUrl: `${endpoint}${bucket}/eye_colors/eye_blue.svg`,
        },
        {
            name: EyeColors.Green,
            imageUrl: `${endpoint}${bucket}/eye_colors/eye_green.svg`,
        },
        {
            name: EyeColors.Brown,
            imageUrl: `${endpoint}${bucket}/eye_colors/eye_brown.svg`,
        },
        {
            name: EyeColors.Gray,
            imageUrl: `${endpoint}${bucket}/eye_colors/eye_gray.svg`,
        },
    ],
    skins: [
        { name: SkinColors.Pale, hex: '#F7D1B2' },
        { name: SkinColors.Light, hex: '#EAB58E' },
        { name: SkinColors.Medium, hex: '#CE9F7B' },
        { name: SkinColors.Olive, hex: '#BC7751' },
        { name: SkinColors.Brown, hex: '#8F483C' },
        { name: SkinColors.Black, hex: '#3B1E1A' },
    ],
    hairs: [
        { name: HairColors.Platinum, hex: '#FFEECC' },
        { name: HairColors.Blonde, hex: '#C9AB95' },
        { name: HairColors.Brown, hex: '#95570E' },
        { name: HairColors.Black, hex: '#3C180D' },
        { name: HairColors.Gray, hex: '#ABABAB' },
        { name: HairColors.Red, hex: '#D15800' },
        { name: HairColors.DarkRed, hex: '#B60B00' },
        { name: HairColors.Blue, hex: '#2132D1' },
        { name: HairColors.Purple, hex: '#7C29BC' },
        { name: HairColors.Green, hex: '#0E8A04' },
        { name: HairColors.Yellow, hex: '#F9D102' },
        { name: HairColors.Pink, hex: '#E29AFB' },
    ],
};
