import { IsInt, IsNumber, IsOptional, Max, Min } from 'class-validator';

export class CreateBodyMeasurementDto {
    @IsNumber(
        { maxDecimalPlaces: 2 },
        {
            message:
                'Height must be a valid number with up to 2 decimal places',
        },
    )
    @Min(0, { message: 'Height must be at least 0' })
    @Max(999.99, { message: 'Height cannot exceed 999.99' })
    height: number;

    @IsOptional()
    @IsNumber(
        { maxDecimalPlaces: 2 },
        {
            message:
                'Weight must be a valid number with up to 2 decimal places',
        },
    )
    @Min(0, { message: 'Weight must be at least 0' })
    @Max(999.99, { message: 'Weight cannot exceed 999.99' })
    weight?: number;

    @IsOptional()
    @IsNumber(
        { maxDecimalPlaces: 2 },
        { message: 'Chest must be a valid number with up to 2 decimal places' },
    )
    @Min(0, { message: 'Chest must be at least 0' })
    @Max(999.99, { message: 'Chest cannot exceed 999.99' })
    chest?: number;

    @IsOptional()
    @IsNumber(
        { maxDecimalPlaces: 2 },
        { message: 'Waist must be a valid number with up to 2 decimal places' },
    )
    @Min(0, { message: 'Waist must be at least 0' })
    @Max(999.99, { message: 'Waist cannot exceed 999.99' })
    waist?: number;

    @IsOptional()
    @IsNumber(
        { maxDecimalPlaces: 2 },
        { message: 'Hips must be a valid number with up to 2 decimal places' },
    )
    @Min(0, { message: 'Hips must be at least 0' })
    @Max(999.99, { message: 'Hips cannot exceed 999.99' })
    hips?: number;

    @Min(0, { message: 'Clothing Size must be at least 0' })
    @Max(999, { message: 'Clothing Size cannot exceed 999' })
    @IsInt({
        message: 'Clothing Size be a valid integer',
    })
    clothingSize: number;

    @IsOptional()
    @IsNumber(
        { maxDecimalPlaces: 1 },
        {
            message:
                'Shoe size must be a valid number with up to 1 decimal place',
        },
    )
    @Min(0, { message: 'Shoe size must be at least 0' })
    @Max(99.9, { message: 'Shoe size cannot exceed 99.9' })
    shoeSize?: number;
}
