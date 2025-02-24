import {
    Table,
    TableForeignKey,
    type MigrationInterface,
    type QueryRunner,
} from 'typeorm';

export class CreateOutfitsTables1740393458686 implements MigrationInterface {
    public async up(queryRunner: QueryRunner): Promise<void> {
        await queryRunner.createTable(
            new Table({
                name: 'outfits',
                columns: [
                    {
                        name: 'id',
                        type: 'int',
                        isPrimary: true,
                        isGenerated: true,
                        generationStrategy: 'increment',
                    },
                    { name: 'name', type: 'varchar', isNullable: false },
                    { name: 'user_id', type: 'int', isNullable: false },
                    { name: 'occasion_id', type: 'int', isNullable: true },
                    {
                        name: 'created_at',
                        type: 'timestamp',
                        default: 'CURRENT_TIMESTAMP',
                        isNullable: false,
                    },
                    {
                        name: 'updated_at',
                        type: 'timestamp',
                        default: 'CURRENT_TIMESTAMP',
                        isNullable: false,
                    },
                ],
                foreignKeys: [
                    new TableForeignKey({
                        columnNames: ['user_id'],
                        referencedColumnNames: ['id'],
                        referencedTableName: 'users',
                        onDelete: 'CASCADE',
                    }),
                    new TableForeignKey({
                        columnNames: ['occasion_id'],
                        referencedColumnNames: ['id'],
                        referencedTableName: 'occasions',
                        onDelete: 'SET NULL',
                    }),
                ],
            }),
        );

        await queryRunner.createTable(
            new Table({
                name: 'outfits_items',
                columns: [
                    { name: 'outfit_id', type: 'int', isPrimary: true },
                    { name: 'item_id', type: 'int', isPrimary: true },
                ],
                foreignKeys: [
                    new TableForeignKey({
                        columnNames: ['outfit_id'],
                        referencedColumnNames: ['id'],
                        referencedTableName: 'outfits',
                        onDelete: 'CASCADE',
                    }),
                    new TableForeignKey({
                        columnNames: ['item_id'],
                        referencedColumnNames: ['id'],
                        referencedTableName: 'items',
                        onDelete: 'CASCADE',
                    }),
                ],
            }),
        );
    }

    public async down(queryRunner: QueryRunner): Promise<void> {
        await queryRunner.dropTable('outfits_items');
        await queryRunner.dropTable('outfits');
    }
}
