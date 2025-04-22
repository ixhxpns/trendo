import { IsNotEmpty, IsArray } from 'class-validator';

export class CreateItemFromDefaultDto {
    @IsArray()
    @IsNotEmpty()
    defaultItemIds: number[];
}
