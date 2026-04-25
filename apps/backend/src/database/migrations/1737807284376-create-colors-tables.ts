import type { MigrationInterface, QueryRunner } from 'typeorm';
import { Table, TableColumn, TableForeignKey, TableIndex } from 'typeorm';

import { Color } from '@/application/modules/color/models/color.model';

export class CreateColorsTables1737807284376 implements MigrationInterface {
    public async up(queryRunner: QueryRunner): Promise<void> {
        await queryRunner.createTable(
            new Table({
                name: 'colors',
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
                        name: 'hex',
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
                name: 'colors_users',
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
                        name: 'color_id',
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
                        columnNames: ['color_id'],
                        referencedColumnNames: ['id'],
                        referencedTableName: 'colors',
                        onDelete: 'CASCADE',
                    }),
                ],
                indices: [
                    new TableIndex({
                        name: 'idx_colors_user_id',
                        columnNames: ['user_id'],
                    }),
                    new TableIndex({
                        name: 'idx_colors_color_id',
                        columnNames: ['color_id'],
                    }),
                ],
            }),
        );

        await queryRunner.manager
            .createQueryBuilder()
            .insert()
            .into(Color)
            .values([
                { name: 'Pastel Pink', hex: '#FFD1DC' },
                { name: 'Black', hex: '#1E1E1E' },
                { name: 'White', hex: '#FFFFFF' },
                { name: 'Red', hex: '#FF0000' },
                { name: 'Blue', hex: '#0000FF' },
                { name: 'Beige', hex: '#F5F5DC' },
                { name: 'Olive Green', hex: '#808000' },
                { name: 'Orange', hex: '#FFC045' },
                { name: 'Green', hex: '#008000' },
                { name: 'Deep Red', hex: '#D50505' },
                { name: 'Lavender', hex: '#E6E6FA' },
                { name: 'Sky Blue', hex: '#87CEEB' },
                { name: 'Violet', hex: '#8F00FF' },
                { name: 'Mustard', hex: '#FFDB58' },
                { name: 'Gray', hex: '#808080' },
                { name: 'Brown', hex: '#D2691E' },
                { name: 'Other', hex: '#F2F2F2' },
            ])
            .execute();
    }

    public async down(queryRunner: QueryRunner): Promise<void> {
        await queryRunner.dropTable('colors_users');
        await queryRunner.dropTable('colors');
    }
}
