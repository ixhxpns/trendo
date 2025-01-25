import {
    Table,
    TableColumn,
    TableForeignKey,
    TableIndex,
    type MigrationInterface,
    type QueryRunner,
} from 'typeorm';

export class CreateStylePreferencesTable1737392961385
    implements MigrationInterface
{
    public async up(queryRunner: QueryRunner): Promise<void> {
        await queryRunner.createTable(
            new Table({
                name: 'styles',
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
                name: 'styles_users',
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
                        name: 'style_id',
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
                        columnNames: ['style_id'],
                        referencedColumnNames: ['id'],
                        referencedTableName: 'styles',
                        onDelete: 'CASCADE',
                    }),
                ],
                indices: [
                    new TableIndex({
                        name: 'idx_style_preferences_user_id',
                        columnNames: ['user_id'],
                    }),
                    new TableIndex({
                        name: 'idx_style_preferences_style_id',
                        columnNames: ['style_id'],
                    }),
                ],
            }),
        );
        await queryRunner.manager
            .createQueryBuilder()
            .insert()
            .into('styles')
            .values([
                { name: 'Casual' },
                { name: 'Preppy' },
                { name: 'Vintage' },
                { name: 'Minimalist' },
                { name: 'Streetwear' },
                { name: 'Bohemian' },
                { name: 'Classic' },
                { name: 'Punk' },
                { name: 'Chic' },
                { name: 'Grunge' },
            ])
            .execute();
    }

    public async down(queryRunner: QueryRunner): Promise<void> {
        await queryRunner.dropTable('styles_users');
        await queryRunner.dropTable('styles');
    }
}
