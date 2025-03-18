import {
    Table,
    TableColumn,
    type MigrationInterface,
    type QueryRunner,
} from 'typeorm';

import { DefaultItem } from '@/application/modules/item/models/default.item.model';

export class CreateDefaultItemsTable1739383462472
    implements MigrationInterface
{
    public async up(queryRunner: QueryRunner): Promise<void> {
        await queryRunner.createTable(
            new Table({
                name: 'default_items',
                columns: [
                    new TableColumn({
                        name: 'id',
                        type: 'int',
                        isPrimary: true,
                        isGenerated: true,
                        generationStrategy: 'increment',
                    }),
                    new TableColumn({
                        name: 'subcategory_id',
                        type: 'int',
                        isNullable: false,
                    }),
                    new TableColumn({
                        name: 'name',
                        type: 'varchar',
                        isNullable: false,
                    }),
                    new TableColumn({
                        name: 'color',
                        type: 'varchar',
                        isNullable: false,
                    }),
                    new TableColumn({
                        name: 'pattern',
                        type: 'varchar',
                        isNullable: false,
                    }),
                    new TableColumn({
                        name: 'brand',
                        type: 'varchar',
                        isNullable: false,
                    }),
                    new TableColumn({
                        name: 'description',
                        type: 'varchar',
                        isNullable: true,
                    }),
                    new TableColumn({
                        name: 'image',
                        type: 'varchar',
                        isNullable: true,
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
            true,
        );

        const endpoint = process.env.AWS_ENDPOINT ?? 'http://localhost:9000';
        const bucket = process.env.AWS_BUCKET ?? 'my-bucket';

        await queryRunner.manager
            .createQueryBuilder()
            .insert()
            .into(DefaultItem)
            .values([
                {
                    subcategory: { id: 2 },
                    name: 'Basic T-Shirt',
                    color: 'White',
                    pattern: 'Solid',
                    brand: 'Generic',
                    description: 'Classic white T-shirt',
                    image: `${endpoint}${bucket}/default_items/Classic_T-shirt_White_1.jpg`,
                },
                {
                    subcategory: { id: 13 },
                    name: 'Denim Jeans',
                    color: 'Blue',
                    pattern: 'Solid',
                    brand: 'Levi’s',
                    description: 'Classic blue jeans',
                    image: `${endpoint}${bucket}/default_items/classic_blue_jeans.png`,
                },
            ])
            .execute();
    }

    public async down(queryRunner: QueryRunner): Promise<void> {
        await queryRunner.dropTable('default_items');
    }
}
