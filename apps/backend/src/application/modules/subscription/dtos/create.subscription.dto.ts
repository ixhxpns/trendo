import { IsNotEmpty, IsString, MaxLength } from 'class-validator';
import { Transform, Type } from 'class-transformer';

export class CreateSubscriptionDto {
    @IsString()
    @IsNotEmpty()
    @MaxLength(32)
    type: string;

    @IsNotEmpty()
    @Type(() => Date)
    @Transform(({ value }) => new Date(Number(value)))
    startDate: Date;

    @IsNotEmpty()
    @Type(() => Date)
    @Transform(({ value }) => new Date(Number(value)))
    endDate: Date;

    @IsString()
    description: string;
}
