import type { MigrationInterface, QueryRunner } from 'typeorm';
import { Table, TableColumn, TableForeignKey, TableIndex } from 'typeorm';

import { BrandCategory } from '@/application/modules/brand/models/brand.category.model';
import { Brand } from '@/application/modules/brand/models/brand.model';

export class CreateBrandPreferencesTable1742331870435
    implements MigrationInterface
{
    public async up(queryRunner: QueryRunner): Promise<void> {
        await queryRunner.createTable(
            new Table({
                name: 'brand_categories',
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

        await queryRunner.createTable(
            new Table({
                name: 'brands',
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
                        name: 'image_url',
                        type: 'varchar',
                        isNullable: true,
                    }),
                    new TableColumn({
                        name: 'brand_category_id',
                        type: 'int',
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
                foreignKeys: [
                    new TableForeignKey({
                        columnNames: ['brand_category_id'],
                        referencedColumnNames: ['id'],
                        referencedTableName: 'brand_categories',
                        onDelete: 'CASCADE',
                    }),
                ],
            }),
        );

        await queryRunner.createTable(
            new Table({
                name: 'brands_users',
                columns: [
                    new TableColumn({
                        name: 'id',
                        type: 'int',
                        isPrimary: true,
                        isGenerated: true,
                        generationStrategy: 'increment',
                    }),
                    new TableColumn({
                        name: 'user_id',
                        type: 'int',
                        isNullable: false,
                    }),
                    new TableColumn({
                        name: 'brand_id',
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
                        columnNames: ['user_id'],
                        referencedColumnNames: ['id'],
                        referencedTableName: 'users',
                        onDelete: 'CASCADE',
                    }),
                    new TableForeignKey({
                        columnNames: ['brand_id'],
                        referencedColumnNames: ['id'],
                        referencedTableName: 'brands',
                        onDelete: 'CASCADE',
                    }),
                ],
                indices: [
                    new TableIndex({
                        name: 'idx_brand_preferences_user_id',
                        columnNames: ['user_id'],
                    }),
                    new TableIndex({
                        name: 'idx_brand_preferences_brand_id',
                        columnNames: ['brand_id'],
                    }),
                ],
            }),
        );

        const fastCategory = await queryRunner.manager.save(BrandCategory, {
            name: 'Fast fashion',
        });
        const premiumCategory = await queryRunner.manager.save(BrandCategory, {
            name: 'Premium',
        });
        const luxuryCategory = await queryRunner.manager.save(BrandCategory, {
            name: 'Luxury',
        });

        const endpoint = process.env.AWS_ENDPOINT ?? 'http://localhost:9000/';
        const bucket = process.env.AWS_BUCKET ?? 'my-bucket';

        await queryRunner.manager
            .createQueryBuilder()
            .insert()
            .into(Brand)
            .values([
                {
                    name: 'ZARA',
                    imageUrl: `${endpoint}${bucket}/brands/zara.png`,
                    category: { id: fastCategory.id },
                },
                {
                    name: 'MANGO',
                    imageUrl: `${endpoint}${bucket}/brands/mango.png`,
                    category: { id: fastCategory.id },
                },
                {
                    name: 'RESERVED',
                    imageUrl: `${endpoint}${bucket}/brands/reserved.png`,
                    category: { id: fastCategory.id },
                },
                {
                    name: 'FOREVER 21',
                    imageUrl: `${endpoint}${bucket}/brands/forever21.png`,
                    category: { id: fastCategory.id },
                },
                {
                    name: 'Uniqlo',
                    imageUrl: `${endpoint}${bucket}/brands/uniqlo.png`,
                    category: { id: fastCategory.id },
                },
                {
                    name: 'Other fast fashion brands',
                    imageUrl: '',
                    category: { id: fastCategory.id },
                },
                //
                {
                    name: 'COS',
                    imageUrl: `${endpoint}${bucket}/brands/cos.png`,
                    category: { id: premiumCategory.id },
                },

                {
                    name: 'SANDRO',
                    imageUrl: `${endpoint}${bucket}/brands/sandro.png`,
                    category: { id: premiumCategory.id },
                },
                {
                    name: 'maje',
                    imageUrl: `${endpoint}${bucket}/brands/maje.png`,
                    category: { id: premiumCategory.id },
                },
                {
                    name: 'ALLSAINTS',
                    imageUrl: `${endpoint}${bucket}/brands/allsaints.png`,
                    category: { id: premiumCategory.id },
                },
                {
                    name: 'Other premium brands',
                    imageUrl: '',
                    category: { id: premiumCategory.id },
                },
                //
                {
                    name: 'GUCCI',
                    imageUrl: `${endpoint}${bucket}/brands/gucci.png`,
                    category: { id: luxuryCategory.id },
                },
                {
                    name: 'PRADA',
                    imageUrl: `${endpoint}${bucket}/brands/prada.png`,
                    category: { id: luxuryCategory.id },
                },
                {
                    name: 'CHANEL',
                    imageUrl: `${endpoint}${bucket}/brands/chanel.png`,
                    category: { id: luxuryCategory.id },
                },
                {
                    name: 'Dior',
                    imageUrl: `${endpoint}${bucket}/brands/dior.png`,
                    category: { id: luxuryCategory.id },
                },
                {
                    name: 'LOUIS VUITTON',
                    imageUrl: `${endpoint}${bucket}/brands/louis_vuitton.png`,
                    category: { id: luxuryCategory.id },
                },
                {
                    name: 'Other luxury brands',
                    imageUrl: '',
                    category: { id: luxuryCategory.id },
                },
            ])
            .execute();
    }

    public async down(queryRunner: QueryRunner): Promise<void> {
        await queryRunner.dropTable('brands_users');
        await queryRunner.dropTable('brands');
        await queryRunner.dropTable('brand_categories');
    }
}
