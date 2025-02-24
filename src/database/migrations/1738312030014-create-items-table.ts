import {
    Table,
    TableColumn,
    TableForeignKey,
    TableIndex,
    type MigrationInterface,
    type QueryRunner,
} from 'typeorm';

export class CreateItemsTable1738312030014 implements MigrationInterface {
    public async up(queryRunner: QueryRunner): Promise<void> {
        await queryRunner.createTable(
            new Table({
                name: 'items',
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
                        name: 'wears',
                        type: 'int',
                        isNullable: false,
                        default: 0,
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
                        columnNames: ['subcategory_id'],
                        referencedColumnNames: ['id'],
                        referencedTableName: 'subcategories',
                        onDelete: 'CASCADE',
                    }),
                ],
                indices: [
                    new TableIndex({
                        name: 'idx_item_user_id',
                        columnNames: ['subcategory_id'],
                    }),
                    new TableIndex({
                        name: 'idx_item_subcategory_id',
                        columnNames: ['subcategory_id'],
                    }),
                ],
            }),
        );
    }

    public async down(queryRunner: QueryRunner): Promise<void> {
        await queryRunner.dropTable('items');
    }
}
