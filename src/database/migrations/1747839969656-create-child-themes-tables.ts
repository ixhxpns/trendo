import {
    Table,
    TableColumn,
    TableForeignKey,
    TableIndex,
    type MigrationInterface,
    type QueryRunner,
} from 'typeorm';

import { ChildTheme } from '@/application/modules/child-theme/models/child-theme.model';

export class CreateChildThemesTable1747839969656 implements MigrationInterface {
    public async up(queryRunner: QueryRunner): Promise<void> {
        await queryRunner.createTable(
            new Table({
                name: 'child_themes',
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
                name: 'child_themes_users',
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
                        name: 'child_theme_id',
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
                        columnNames: ['child_theme_id'],
                        referencedColumnNames: ['id'],
                        referencedTableName: 'child_themes',
                        onDelete: 'CASCADE',
                    }),
                ],
                indices: [
                    new TableIndex({
                        name: 'idx_child_themes_user_id',
                        columnNames: ['user_id'],
                    }),
                    new TableIndex({
                        name: 'idx_child_themes_child_theme_id',
                        columnNames: ['child_theme_id'],
                    }),
                ],
            }),
        );

        const endpoint = process.env.S3_ENDPOINT ?? 'http://localhost:9000';
        const bucket = process.env.S3_BUCKET ?? 'my-bucket';
        await queryRunner.manager
            .createQueryBuilder()
            .insert()
            .into(ChildTheme)
            .values([
                {
                    name: 'Dinosaurs',
                    imageUrl: `${endpoint}${bucket}/child_themes/dinosaurs.svg`,
                },
                {
                    name: 'Princesses',
                    imageUrl: `${endpoint}${bucket}/child_themes/princesses.svg`,
                },
                {
                    name: 'Superheroes',
                    imageUrl: `${endpoint}${bucket}/child_themes/superheroes.svg`,
                },
                {
                    name: 'Sports',
                    imageUrl: `${endpoint}${bucket}/child_themes/sports.svg`,
                },
                {
                    name: 'Animals',
                    imageUrl: `${endpoint}${bucket}/child_themes/animals.svg`,
                },
                {
                    name: 'Games',
                    imageUrl: `${endpoint}${bucket}/child_themes/games.svg`,
                },
            ])
            .execute();
    }

    public async down(queryRunner: QueryRunner): Promise<void> {
        await queryRunner.dropTable('child_themes_users');
        await queryRunner.dropTable('child_themes');
    }
}
