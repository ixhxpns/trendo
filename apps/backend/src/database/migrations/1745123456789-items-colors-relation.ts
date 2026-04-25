import {
    Table,
    TableForeignKey,
    TableColumn,
    type MigrationInterface,
    type QueryRunner,
} from 'typeorm';

export class ItemsColorsRelation1745123456789 implements MigrationInterface {
    public async up(queryRunner: QueryRunner): Promise<void> {
        await queryRunner.createTable(
            new Table({
                name: 'items_colors',
                columns: [
                    {
                        name: 'item_id',
                        type: 'int',
                        isPrimary: true,
                    },
                    {
                        name: 'color_id',
                        type: 'int',
                        isPrimary: true,
                    },
                ],
                foreignKeys: [
                    new TableForeignKey({
                        columnNames: ['item_id'],
                        referencedColumnNames: ['id'],
                        referencedTableName: 'items',
                        onDelete: 'CASCADE',
                    }),
                    new TableForeignKey({
                        columnNames: ['color_id'],
                        referencedColumnNames: ['id'],
                        referencedTableName: 'colors',
                        onDelete: 'CASCADE',
                    }),
                ],
            }),
        );

        const items = await queryRunner.query('SELECT id, color FROM items');

        const insertPromises = items.map(async (item) => {
            const colorResult = await queryRunner.query(
                'SELECT id FROM colors WHERE name = $1 LIMIT 1',
                [item.color],
            );

            if (colorResult.length > 0) {
                const colorId = colorResult[0].id;

                return queryRunner.query(
                    'INSERT INTO items_colors (item_id, color_id) VALUES ($1, $2)',
                    [item.id, colorId],
                );
            }
        });

        await Promise.all(insertPromises);

        await queryRunner.dropColumn('items', 'color');
    }

    public async down(queryRunner: QueryRunner): Promise<void> {
        await queryRunner.addColumn(
            'items',
            new TableColumn({
                name: 'color',
                type: 'varchar',
                length: '255',
                isNullable: false,
                default: "'White'",
            }),
        );

        const itemColors = await queryRunner.query(`
            SELECT ic.item_id, c.name as color_name 
            FROM items_colors ic
            JOIN colors c ON c.id = ic.color_id
        `);

        const updatePromises = itemColors.map((ic) =>
            queryRunner.query('UPDATE items SET color = $1 WHERE id = $2', [
                ic.color_name,
                ic.item_id,
            ]),
        );

        await Promise.all(updatePromises);

        await queryRunner.dropTable('items_colors');
    }
}
