import {
    Body,
    Controller,
    Delete,
    Get,
    HttpCode,
    HttpStatus,
    Param,
    ParseIntPipe,
    Post,
    UploadedFile,
    UseInterceptors,
} from '@nestjs/common';
import { ApiOkResponse, ApiTags } from '@nestjs/swagger';
import { FileInterceptor } from '@nestjs/platform-express';

import { HttpUser } from '@/common';
import { multerOptions } from '@/common/multer.config';

import { User } from '../user/models/user.model';

import { ItemService } from './item.service';
import { UpdateItemDto } from './dtos/update.item.dto';
import type { Item } from './models/item.model';
import { CreateItemDto } from './dtos/create.item.dto';

@ApiTags('Item')
@Controller('item')
export class ItemController {
    constructor(private readonly service: ItemService) {}

    @Get(':subcategoryId')
    @ApiOkResponse({ type: Body })
    @HttpCode(HttpStatus.OK)
    getItemsByCategory(
        @Param('subcategoryId', ParseIntPipe) subcategoryId: number,
        @HttpUser() user: User,
    ) {
        return this.service.findAllBySubcategory(subcategoryId, user);
    }

    @Get()
    @ApiOkResponse({ type: Body })
    @HttpCode(HttpStatus.OK)
    getItems(@HttpUser() user: User) {
        return this.service.findAll(user);
    }

    @Post(':id')
    @ApiOkResponse({ type: Body })
    @HttpCode(HttpStatus.OK)
    @UseInterceptors(FileInterceptor('image', multerOptions))
    updateItem(
        @UploadedFile() file: Express.Multer.File,

        @HttpUser() user: User,
        @Body() dto: UpdateItemDto,
        @Param('id', ParseIntPipe) id: number,
    ) {
        return this.service.updateItem(id, user, dto, file);
    }

    @Post()
    @ApiOkResponse({ type: Body })
    @HttpCode(HttpStatus.OK)
    @UseInterceptors(FileInterceptor('image', multerOptions))
    createItem(
        @UploadedFile() file: Express.Multer.File,
        @HttpUser() user: User,
        @Body() dto: CreateItemDto,
    ) {
        return this.service.createAndSave(dto, user, file);
    }

    @Delete(':id')
    @ApiOkResponse({ type: User })
    @HttpCode(HttpStatus.OK)
    async deleteSelf(
        @HttpUser() user: User,
        @Param('id', ParseIntPipe) id: number,
    ): Promise<Item> {
        return this.service.deleteItem(id, user);
    }
}
