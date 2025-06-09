import {
    Table,
    TableForeignKey,
    type MigrationInterface,
    type QueryRunner,
} from 'typeorm';

export class CreateOutfitChecksTable1749484646364
    implements MigrationInterface
{
    public async up(queryRunner: QueryRunner): Promise<void> {
        await queryRunner.createTable(
            new Table({
                name: 'outfit_checks',
                columns: [
                    {
                        name: 'id',
                        type: 'int',
                        isPrimary: true,
                        isGenerated: true,
                        generationStrategy: 'increment',
                    },
                    { name: 'user_id', type: 'int', isNullable: false },
                    { name: 'occasion_id', type: 'int', isNullable: true },
                    {
                        name: 'image',
                        type: 'varchar',
                        isNullable: false,
                    },
                    {
                        name: 'general_feedback',
                        type: 'text',
                        isNullable: true,
                    },
                    {
                        name: 'style',
                        type: 'text',
                        isNullable: true,
                    },
                    {
                        name: 'color_pattern',
                        type: 'text',
                        isNullable: true,
                    },
                    {
                        name: 'clothes_match',
                        type: 'text',
                        isNullable: true,
                    },
                    {
                        name: 'tips_tricks',
                        type: 'text',
                        isNullable: true,
                    },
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
                indices: [
                    {
                        name: 'IDX_OUTFIT_USER_ID',
                        columnNames: ['user_id'],
                    },
                    {
                        name: 'IDX_OUTFIT_OCCASION_ID',
                        columnNames: ['occasion_id'],
                    },
                ],
            }),
        );
    }

    public async down(queryRunner: QueryRunner): Promise<void> {
        await queryRunner.dropTable('outfit_checks');
    }
}
