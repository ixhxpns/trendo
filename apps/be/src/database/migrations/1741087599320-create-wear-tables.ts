import {
    Table,
    TableColumn,
    TableForeignKey,
    TableIndex,
    type MigrationInterface,
    type QueryRunner,
} from 'typeorm';

export class CreateWearTables1741087599320 implements MigrationInterface {
    public async up(queryRunner: QueryRunner): Promise<void> {
        await queryRunner.createTable(
            new Table({
                name: 'item_wears',
                columns: [
                    new TableColumn({
                        name: 'id',
                        type: 'int',
                        isPrimary: true,
                        isGenerated: true,
                        generationStrategy: 'increment',
                    }),
                    new TableColumn({
                        name: 'item_id',
                        type: 'int',
                        isNullable: false,
                    }),
                    new TableColumn({
                        name: 'user_id',
                        type: 'int',
                        isNullable: false,
                    }),
                    new TableColumn({
                        name: 'calendar_id',
                        type: 'int',
                        isNullable: true,
                    }),
                    new TableColumn({
                        name: 'worn_at',
                        type: 'timestamp',
                        default: 'CURRENT_TIMESTAMP',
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
                        columnNames: ['item_id'],
                        referencedColumnNames: ['id'],
                        referencedTableName: 'items',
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
                        name: 'idx_item_wear_item_id',
                        columnNames: ['item_id'],
                    }),
                    new TableIndex({
                        name: 'idx_item_wear_user_id',
                        columnNames: ['user_id'],
                    }),
                ],
            }),
        );

        await queryRunner.createTable(
            new Table({
                name: 'outfit_wears',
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
                        isNullable: false,
                    }),
                    new TableColumn({
                        name: 'user_id',
                        type: 'int',
                        isNullable: false,
                    }),
                    new TableColumn({
                        name: 'calendar_id',
                        type: 'int',
                        isNullable: true,
                    }),
                    new TableColumn({
                        name: 'worn_at',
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
                        name: 'idx_outfit_wear_outfit_id',
                        columnNames: ['outfit_id'],
                    }),
                    new TableIndex({
                        name: 'idx_outfit_wear_user_id',
                        columnNames: ['user_id'],
                    }),
                ],
            }),
        );
    }

    public async down(queryRunner: QueryRunner): Promise<void> {
        await queryRunner.dropTable('item_wears');
        await queryRunner.dropTable('outfit_wears');
    }
}
