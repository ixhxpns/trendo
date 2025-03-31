import type { MigrationInterface, QueryRunner } from 'typeorm';
import { Table, TableColumn, TableForeignKey, TableIndex } from 'typeorm';

import { Category } from '@/application/modules/category/models/category.model';
import { Subcategory } from '@/application/modules/subcategory/models/subcategory.model';
import { Supercategory } from '@/application/modules/supercategory/models/supercategory.model';

export class CreateAndSeedCategoriesTables1738083165454
    implements MigrationInterface
{
    public async up(queryRunner: QueryRunner): Promise<void> {
        await queryRunner.createTable(
            new Table({
                name: 'supercategories',
                columns: [
                    new TableColumn({
                        name: 'id',
                        type: 'int',
                        isPrimary: true,
                        isGenerated: true,
                        generationStrategy: 'increment',
                    }),
                    new TableColumn({
                        name: 'name',
                        type: 'varchar',
                        isNullable: false,
                    }),
                    new TableColumn({
                        name: 'created_at',
                        type: 'timestamp',
                        default: 'CURRENT_TIMESTAMP',
                        isNullable: false,
                    }),
                    new TableColumn({
                        name: 'updated_at',
                        type: 'timestamp',
                        default: 'CURRENT_TIMESTAMP',
                        isNullable: false,
                    }),
                ],
            }),
        );

        await queryRunner.manager.save(Supercategory, [
            { name: 'Tops' },
            { name: 'Bottoms' },
            { name: 'Shoes' },
            { name: 'Coats' },
            { name: 'Accessories' },
        ]);
        await queryRunner.createTable(
            new Table({
                name: 'categories',
                columns: [
                    new TableColumn({
                        name: 'id',
                        type: 'int',
                        isPrimary: true,
                        isGenerated: true,
                        generationStrategy: 'increment',
                    }),
                    new TableColumn({
                        name: 'name',
                        type: 'varchar',
                        isNullable: false,
                    }),
                    new TableColumn({
                        name: 'supercategory_id',
                        type: 'int',
                        isNullable: false,
                    }),
                    new TableColumn({
                        name: 'created_at',
                        type: 'timestamp',
                        default: 'CURRENT_TIMESTAMP',
                        isNullable: false,
                    }),
                    new TableColumn({
                        name: 'updated_at',
                        type: 'timestamp',
                        default: 'CURRENT_TIMESTAMP',
                        isNullable: false,
                    }),
                ],
                foreignKeys: [
                    new TableForeignKey({
                        columnNames: ['supercategory_id'],
                        referencedColumnNames: ['id'],
                        referencedTableName: 'supercategories',
                        onDelete: 'CASCADE',
                    }),
                ],
                indices: [
                    new TableIndex({
                        name: 'idx_category_supercategory_id',
                        columnNames: ['supercategory_id'],
                    }),
                ],
            }),
        );

        await queryRunner.manager.save(Category, [
            { name: 'T-Shirt', supercategory: { id: 1 } },
            { name: 'Long Sleeve', supercategory: { id: 1 } },
            { name: 'Pants', supercategory: { id: 2 } },
            { name: 'Shoes', supercategory: { id: 3 } },
            { name: 'Shirt', supercategory: { id: 1 } },
            { name: 'Dress', supercategory: { id: 1 } },
            { name: 'Outwear', supercategory: { id: 4 } },
            { name: 'Shorts', supercategory: { id: 2 } },
            { name: 'Hat', supercategory: { id: 5 } },
            { name: 'Skirt', supercategory: { id: 2 } },
            { name: 'Polo', supercategory: { id: 1 } },
            { name: 'Undershirt', supercategory: { id: 1 } },
            { name: 'Blazer', supercategory: { id: 1 } },
            { name: 'Hoodie', supercategory: { id: 1 } },
            { name: 'Body', supercategory: { id: 1 } },
            { name: 'Top', supercategory: { id: 1 } },
            { name: 'Blouse', supercategory: { id: 1 } },
        ]);
        await queryRunner.createTable(
            new Table({
                name: 'subcategories',
                columns: [
                    new TableColumn({
                        name: 'id',
                        type: 'int',
                        isPrimary: true,
                        isGenerated: true,
                        generationStrategy: 'increment',
                    }),
                    new TableColumn({
                        name: 'name',
                        type: 'varchar',
                        isNullable: false,
                    }),
                    new TableColumn({
                        name: 'category_id',
                        type: 'int',
                        isNullable: false,
                    }),
                    new TableColumn({
                        name: 'created_at',
                        type: 'timestamp',
                        default: 'CURRENT_TIMESTAMP',
                        isNullable: false,
                    }),
                    new TableColumn({
                        name: 'updated_at',
                        type: 'timestamp',
                        default: 'CURRENT_TIMESTAMP',
                        isNullable: false,
                    }),
                ],
                foreignKeys: [
                    new TableForeignKey({
                        columnNames: ['category_id'],
                        referencedColumnNames: ['id'],
                        referencedTableName: 'categories',
                        onDelete: 'CASCADE',
                    }),
                ],
                indices: [
                    new TableIndex({
                        name: 'idx_subcategory_category_id',
                        columnNames: ['category_id'],
                    }),
                ],
            }),
        );

        await queryRunner.manager.save(Subcategory, [
            { name: 'Graphic T-Shirts', category: { id: 1 } },
            { name: 'Plain T-Shirts', category: { id: 1 } },
            { name: 'Oversized T-Shirts', category: { id: 1 } },
            { name: 'Fitted T-Shirts', category: { id: 1 } },
            { name: 'Cropped T-Shirts', category: { id: 1 } },
            { name: 'Henley T-Shirts', category: { id: 1 } },

            { name: 'Casual Long Sleeve', category: { id: 2 } },
            { name: 'Formal Long Sleeve', category: { id: 2 } },
            { name: 'Thermal Long Sleeve', category: { id: 2 } },
            { name: 'Oversized Long Sleeve', category: { id: 2 } },
            { name: 'Fitted Long Sleeve', category: { id: 2 } },
            { name: 'Long Sleeve Tunics', category: { id: 2 } },

            { name: 'Jeans', category: { id: 3 } },
            { name: 'Chinos', category: { id: 3 } },
            { name: 'Joggers', category: { id: 3 } },
            { name: 'Cargo Pants', category: { id: 3 } },
            { name: 'Leggings', category: { id: 3 } },
            { name: 'Formal Trousers', category: { id: 3 } },
            { name: 'Culottes', category: { id: 3 } },

            { name: 'Sneakers', category: { id: 4 } },
            { name: 'Loafers', category: { id: 4 } },
            { name: 'Sandals', category: { id: 4 } },
            { name: 'Boots', category: { id: 4 } },
            { name: 'Heels', category: { id: 4 } },
            { name: 'Flats', category: { id: 4 } },
            { name: 'Athletic Shoes', category: { id: 4 } },
            { name: 'Oxfords', category: { id: 4 } },

            { name: 'Casual Shirts', category: { id: 5 } },
            { name: 'Formal Shirts', category: { id: 5 } },
            { name: 'Denim Shirts', category: { id: 5 } },
            { name: 'Flannel Shirts', category: { id: 5 } },
            { name: 'Printed Shirts', category: { id: 5 } },
            { name: 'Linen Shirts', category: { id: 5 } },

            { name: 'Casual Dresses', category: { id: 6 } },
            { name: 'Formal Dresses', category: { id: 6 } },
            { name: 'Maxi Dresses', category: { id: 6 } },
            { name: 'Mini Dresses', category: { id: 6 } },
            { name: 'Midi Dresses', category: { id: 6 } },
            { name: 'Bodycon Dresses', category: { id: 6 } },
            { name: 'Shift Dresses', category: { id: 6 } },
            { name: 'Wrap Dresses', category: { id: 6 } },
            { name: 'Cocktail Dresses', category: { id: 6 } },

            { name: 'Jackets (Bomber, Denim, Puffer)', category: { id: 7 } },
            { name: 'Coats (Trench, Parka, Overcoat)', category: { id: 7 } },
            { name: 'Blazers', category: { id: 7 } },
            { name: 'Cardigans', category: { id: 7 } },
            { name: 'Vests', category: { id: 7 } },
            { name: 'Ponchos', category: { id: 7 } },
            { name: 'Raincoats', category: { id: 7 } },

            { name: 'Denim Shorts', category: { id: 8 } },
            { name: 'Cargo Shorts', category: { id: 8 } },
            { name: 'Athletic Shorts', category: { id: 8 } },
            { name: 'Chino Shorts', category: { id: 8 } },
            { name: 'High-Waisted Shorts', category: { id: 8 } },
            { name: 'Bermuda Shorts', category: { id: 8 } },

            { name: 'Baseball Caps', category: { id: 9 } },
            { name: 'Beanies', category: { id: 9 } },
            { name: 'Fedoras', category: { id: 9 } },
            { name: 'Sun Hats', category: { id: 9 } },
            { name: 'Bucket Hats', category: { id: 9 } },
            { name: 'Visors', category: { id: 9 } },

            { name: 'Mini Skirts', category: { id: 10 } },
            { name: 'Midi Skirts', category: { id: 10 } },
            { name: 'Maxi Skirts', category: { id: 10 } },
            { name: 'Pleated Skirts', category: { id: 10 } },
            { name: 'Pencil Skirts', category: { id: 10 } },
            { name: 'Wrap Skirts', category: { id: 10 } },
            { name: 'A-line Skirts', category: { id: 10 } },

            { name: 'Casual Polos', category: { id: 11 } },
            { name: 'Formal Polos', category: { id: 11 } },
            { name: 'Striped Polos', category: { id: 11 } },
            { name: 'Solid Color Polos', category: { id: 11 } },
            { name: 'Long Sleeve Polos', category: { id: 11 } },
            { name: 'Slim Fit Polos', category: { id: 11 } },

            { name: 'Sleeveless Undershirts', category: { id: 12 } },
            { name: 'Short Sleeve Undershirts', category: { id: 12 } },
            { name: 'Long Sleeve Undershirts', category: { id: 12 } },
            { name: 'Thermal Undershirts', category: { id: 12 } },
            { name: 'Compression Undershirts', category: { id: 12 } },

            { name: 'Casual Blazers', category: { id: 13 } },
            { name: 'Formal Blazers', category: { id: 13 } },
            { name: 'Single-Breasted Blazers', category: { id: 13 } },
            { name: 'Double-Breasted Blazers', category: { id: 13 } },
            { name: 'Slim Fit Blazers', category: { id: 13 } },
            { name: 'Oversized Blazers', category: { id: 13 } },

            { name: 'Pullover Hoodies', category: { id: 14 } },
            { name: 'Zip-Up Hoodies', category: { id: 14 } },
            { name: 'Oversized Hoodies', category: { id: 14 } },
            { name: 'Fitted Hoodies', category: { id: 14 } },
            { name: 'Graphic Hoodies', category: { id: 14 } },
            { name: 'Sleeveless Hoodies', category: { id: 14 } },

            { name: 'Bodysuits (Casual, Formal)', category: { id: 15 } },
            { name: 'Lingerie Bodysuits', category: { id: 15 } },
            { name: 'Ribbed Bodysuits', category: { id: 15 } },
            { name: 'Mesh Bodysuits', category: { id: 15 } },
            { name: 'Turtleneck Bodysuits', category: { id: 15 } },

            { name: 'Tank Tops', category: { id: 16 } },
            { name: 'Camisoles', category: { id: 16 } },
            { name: 'Crop Tops', category: { id: 16 } },
            { name: 'Halter Tops', category: { id: 16 } },
            { name: 'Off-Shoulder Tops', category: { id: 16 } },
            { name: 'Peplum Tops', category: { id: 16 } },

            { name: 'Casual Blouses', category: { id: 17 } },
            { name: 'Formal Blouses', category: { id: 17 } },
            { name: 'Sleeveless Blouses', category: { id: 17 } },
            { name: 'Long Sleeve Blouses', category: { id: 17 } },
            { name: 'Wrap Blouses', category: { id: 17 } },
            { name: 'Ruffled Blouses', category: { id: 17 } },
        ]);
    }

    public async down(queryRunner: QueryRunner): Promise<void> {
        await queryRunner.dropTable('categories');
        await queryRunner.dropTable('subcategories');
    }
}
