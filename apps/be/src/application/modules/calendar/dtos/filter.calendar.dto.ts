import { Transform } from 'class-transformer';
import { IsOptional } from 'class-validator';

export class CalendarFilterDto {
    @IsOptional()
    @Transform(({ value }) => Number(value))
    from?: number;

    @IsOptional()
    @Transform(({ value }) => Number(value))
    to?: number;
}
