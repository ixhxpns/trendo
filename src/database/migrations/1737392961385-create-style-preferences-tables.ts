import {
    Table,
    TableColumn,
    TableForeignKey,
    TableIndex,
    type MigrationInterface,
    type QueryRunner,
} from 'typeorm';

import { Style } from '@/application/modules/style/models/style.model';

export class CreateStylePreferencesTable1737392961385
    implements MigrationInterface
{
    public async up(queryRunner: QueryRunner): Promise<void> {
        await queryRunner.createTable(
            new Table({
                name: 'styles',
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
                name: 'styles_users',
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
                        name: 'style_id',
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
                        columnNames: ['style_id'],
                        referencedColumnNames: ['id'],
                        referencedTableName: 'styles',
                        onDelete: 'CASCADE',
                    }),
                ],
                indices: [
                    new TableIndex({
                        name: 'idx_style_preferences_user_id',
                        columnNames: ['user_id'],
                    }),
                    new TableIndex({
                        name: 'idx_style_preferences_style_id',
                        columnNames: ['style_id'],
                    }),
                ],
            }),
        );

        const endpoint = process.env.AWS_ENDPOINT ?? 'http://localhost:9000';
        const bucket = process.env.AWS_BUCKET ?? 'my-bucket';
        await queryRunner.manager
            .createQueryBuilder()
            .insert()
            .into(Style)
            .values([
                {
                    name: 'Casual',
                    imageUrl: `${endpoint}${bucket}/styles/casual.svg`,
                },
                {
                    name: 'Preppy',
                    imageUrl: `${endpoint}${bucket}/styles/preppy.svg`,
                },
                {
                    name: 'Vintage',
                    imageUrl: `${endpoint}${bucket}/styles/vintage.svg`,
                },
                {
                    name: 'Minimalist',
                    imageUrl: `${endpoint}${bucket}/styles/minimalist.svg`,
                },
                {
                    name: 'Streetwear',
                    imageUrl: `${endpoint}${bucket}/styles/streetwear.svg`,
                },
                {
                    name: 'Bohemian',
                    imageUrl: `${endpoint}${bucket}/styles/bohemian.svg`,
                },
                {
                    name: 'Classic',
                    imageUrl: `${endpoint}${bucket}/styles/classic.svg`,
                },
                {
                    name: 'Punk',
                    imageUrl: `${endpoint}${bucket}/styles/punk.svg`,
                },
                {
                    name: 'Chic',
                    imageUrl: `${endpoint}${bucket}/styles/chic.svg`,
                },
                {
                    name: 'Grunge',
                    imageUrl: `${endpoint}${bucket}/styles/grunge.svg`,
                },
            ])
            .execute();
    }

    public async down(queryRunner: QueryRunner): Promise<void> {
        await queryRunner.dropTable('styles_users');
        await queryRunner.dropTable('styles');
    }
}
