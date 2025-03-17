import type { MigrationInterface, QueryRunner } from 'typeorm';
import { Table, TableColumn, TableForeignKey, TableIndex } from 'typeorm';

export class CreateCalendarTable1741875739178 implements MigrationInterface {
    public async up(queryRunner: QueryRunner): Promise<void> {
        await queryRunner.createTable(
            new Table({
                name: 'calendar',
                columns: [
                    new TableColumn({
                        name: 'id',
                        type: 'int',
                        isPrimary: true,
                        isGenerated: true,
                        generationStrategy: 'increment',
                    }),
                    new TableColumn({
                        name: 'outfit_id',
                        type: 'int',
                        isNullable: true,
                    }),
                    new TableColumn({
                        name: 'occasion_id',
                        type: 'int',
                        isNullable: false,
                    }),
                    new TableColumn({
                        name: 'user_id',
                        type: 'int',
                        isNullable: false,
                    }),
                    new TableColumn({
                        name: 'wear_at',
                        type: 'timestamp',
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
                        columnNames: ['outfit_id'],
                        referencedColumnNames: ['id'],
                        referencedTableName: 'outfits',
                        onDelete: 'SET NULL',
                    }),
                    new TableForeignKey({
                        columnNames: ['occasion_id'],
                        referencedColumnNames: ['id'],
                        referencedTableName: 'occasions',
                        onDelete: 'CASCADE',
                    }),
                    new TableForeignKey({
                        columnNames: ['user_id'],
                        referencedColumnNames: ['id'],
                        referencedTableName: 'users',
                        onDelete: 'CASCADE',
                    }),
                ],
                indices: [
                    new TableIndex({
                        name: 'idx_calendar_outfit_id',
                        columnNames: ['outfit_id'],
                    }),
                    new TableIndex({
                        name: 'idx_calendar_occasion_id',
                        columnNames: ['occasion_id'],
                    }),
                    new TableIndex({
                        name: 'idx_calendar_user_id',
                        columnNames: ['user_id'],
                    }),
                ],
            }),
        );
    }

    public async down(queryRunner: QueryRunner): Promise<void> {
        await queryRunner.dropTable('calendar');
    }
}
