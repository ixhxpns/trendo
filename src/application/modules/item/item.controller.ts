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
    Query,
    UploadedFile,
    UseInterceptors,
} from '@nestjs/common';
import { ApiOkResponse, ApiTags } from '@nestjs/swagger';
import { FileInterceptor } from '@nestjs/platform-express';
import type { Pagination, IPaginationMeta } from 'nestjs-typeorm-paginate';

import { HttpUser } from '@/common';
import { multerOptions } from '@/common/multer.config';
import { AbstractFilterDto } from '@/common/dtos/abstract-filter.dto';
import { AllowChild } from '@/common/decorators/allow-child.decorator';

import { User } from '../user/models/user.model';

import { ItemService } from './services/item.service';
import { UpdateItemDto } from './dtos/update.item.dto';
import { Item } from './models/item.model';
import { CreateItemDto } from './dtos/create.item.dto';
import { DefaultItemService } from './services/default.item.service';
import { DefaultItem } from './models/default.item.model';
import { CreateItemFromDefaultDto } from './dtos/create.item.from.default.dto';

@AllowChild()
@ApiTags('Item')
@Controller('item')
export class ItemController {
    constructor(
        private readonly service: ItemService,
        private readonly defaultItemService: DefaultItemService,
    ) {}

    @Get('default')
    @ApiOkResponse({ type: DefaultItem })
    public findDefaultItems(
        @Query() filters: AbstractFilterDto<DefaultItem> = {},
    ): Promise<Pagination<DefaultItem, IPaginationMeta>> {
        return this.defaultItemService.findPaginated(filters);
    }

    @Get('default/:id')
    @ApiOkResponse({ type: DefaultItem })
    public findOneDefaultById(
        @Param('id', ParseIntPipe) id: number,
    ): Promise<DefaultItem> {
        return this.defaultItemService.findOneById(id);
    }

    @Get('not-weared')
    @ApiOkResponse({ type: Body })
    getNotWearedStatistic(@HttpUser() user: User) {
        return this.service.getNotWearedStatistic(user);
    }

    @Get()
    @ApiOkResponse({ type: Item })
    public find(
        @Query() filters: AbstractFilterDto<Item> = {},
        @HttpUser() user: User,
    ): Promise<Pagination<Item, IPaginationMeta>> {
        return this.service.findPaginated(filters, user);
    }

    @Get(':id')
    @ApiOkResponse({ type: Item })
    public findOneById(
        @Param('id', ParseIntPipe) id: number,
        @HttpUser() user: User,
    ): Promise<Item> {
        return this.service.findOneById(id, user);
    }

    @Post('recognition')
    @ApiOkResponse({ type: Item })
    @HttpCode(HttpStatus.OK)
    @UseInterceptors(FileInterceptor('image', multerOptions))
    public createAi(
        @UploadedFile() file: Express.Multer.File,
        @HttpUser() user: User,
    ): Promise<Item> {
        return this.service.recognizeAi(file, user);
    }

    @Post('default/:id')
    @ApiOkResponse({ type: Item })
    @HttpCode(HttpStatus.OK)
    public saveDefaultAsItem(
        @HttpUser() user: User,
        @Param('id', ParseIntPipe) id: number,
    ): Promise<Item> {
        return this.defaultItemService.saveToWardrobe(id, user);
    }

    @Post('defaultArray')
    @ApiOkResponse({ type: Item })
    @HttpCode(HttpStatus.OK)
    public saveDefaultAsItemArray(
        @Body() createOutfitDto: CreateItemFromDefaultDto,
        @HttpUser() user: User,
    ): Promise<Item[]> {
        return this.defaultItemService.saveToWardrobeArray(
            createOutfitDto.defaultItemIds,
            user,
        );
    }

    @Post()
    @ApiOkResponse({ type: Item })
    @HttpCode(HttpStatus.OK)
    @UseInterceptors(FileInterceptor('image', multerOptions))
    public createItem(
        @UploadedFile() file: Express.Multer.File,
        @HttpUser() user: User,
        @Body() dto: CreateItemDto,
    ): Promise<Item> {
        return this.service.createAndSave(dto, user, file);
    }

    @Post(':id')
    @ApiOkResponse({ type: Item })
    @HttpCode(HttpStatus.OK)
    @UseInterceptors(FileInterceptor('image', multerOptions))
    public updateItem(
        @UploadedFile() file: Express.Multer.File,
        @HttpUser() user: User,
        @Body() dto: UpdateItemDto,
        @Param('id', ParseIntPipe) id: number,
    ): Promise<Item> {
        return this.service.updateItem(id, user, dto, file);
    }

    @Delete(':id')
    @ApiOkResponse({ type: Item })
    @HttpCode(HttpStatus.OK)
    public async deleteItem(
        @HttpUser() user: User,
        @Param('id', ParseIntPipe) id: number,
    ): Promise<Item> {
        return this.service.deleteItem(id, user);
    }
}
