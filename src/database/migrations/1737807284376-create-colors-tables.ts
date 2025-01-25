import type { MigrationInterface, QueryRunner } from 'typeorm';
import { Table, TableColumn, TableForeignKey, TableIndex } from 'typeorm';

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

        //seed values
        await queryRunner.manager
            .createQueryBuilder()
            .insert()
            .into('colors')
            .values([
                { name: 'Black' },
                { name: 'White' },
                { name: 'Navy Blue' },
                { name: 'Beige' },
                { name: 'Gray' },
                { name: 'Olive Green' },
                { name: 'Pastel Pink' },
                { name: 'Emerald Green' },
                { name: 'Deep Red' },
                { name: 'Coral' },
                { name: 'Sky Blue' },
                { name: 'Mustard Yellow' },
                { name: 'Lavender' },
                { name: 'Chocolate Brown' },
                { name: 'Other' },
            ])
            .execute();
    }

    public async down(queryRunner: QueryRunner): Promise<void> {
        await queryRunner.dropTable('colors_users');
        await queryRunner.dropTable('colors');
    }
}
