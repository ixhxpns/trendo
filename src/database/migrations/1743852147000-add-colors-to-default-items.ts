import {
    Table,
    TableColumn,
    TableForeignKey,
    type MigrationInterface,
    type QueryRunner,
} from 'typeorm';

export class AddColorsToDefaultItems1743852147000
    implements MigrationInterface
{
    public async up(queryRunner: QueryRunner): Promise<void> {
        await queryRunner.createTable(
            new Table({
                name: 'default_items_colors',
                columns: [
                    new TableColumn({
                        name: 'default_item_id',
                        type: 'int',
                    }),
                    new TableColumn({
                        name: 'color_id',
                        type: 'int',
                    }),
                ],
                foreignKeys: [
                    new TableForeignKey({
                        columnNames: ['default_item_id'],
                        referencedColumnNames: ['id'],
                        referencedTableName: 'default_items',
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

        const defaultItems = await queryRunner.query(
            'SELECT id, color FROM default_items',
        );

        const promises = defaultItems.map(async (item) => {
            const colorResult = await queryRunner.query(
                'SELECT id FROM colors WHERE name = $1 LIMIT 1',
                [item.color],
            );

            const colorId = colorResult[0].id;

            return queryRunner.query(
                'INSERT INTO default_items_colors (default_item_id, color_id) VALUES ($1, $2)',
                [item.id, colorId],
            );
        });

        await Promise.all(promises);
    }

    public async down(queryRunner: QueryRunner): Promise<void> {
        await queryRunner.dropTable('default_items_colors');
    }
}
