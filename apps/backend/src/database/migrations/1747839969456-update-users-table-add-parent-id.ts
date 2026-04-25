import {
    TableColumn,
    TableForeignKey,
    TableIndex,
    type MigrationInterface,
    type QueryRunner,
} from 'typeorm';

export class UpdateUsersTableAddParentId1747839969456
    implements MigrationInterface
{
    public async up(queryRunner: QueryRunner): Promise<void> {
        await queryRunner.addColumn(
            'users',
            new TableColumn({
                name: 'parent_id',
                type: 'int',
                isNullable: true,
            }),
        );

        await queryRunner.addColumn(
            'users',
            new TableColumn({
                name: 'is_child',
                type: 'boolean',
                default: false,
            }),
        );

        await queryRunner.createForeignKey(
            'users',
            new TableForeignKey({
                columnNames: ['parent_id'],
                referencedColumnNames: ['id'],
                referencedTableName: 'users',
                onDelete: 'CASCADE',
            }),
        );

        await queryRunner.createIndex(
            'users',
            new TableIndex({
                name: 'idx_users_parent_id',
                columnNames: ['parent_id'],
            }),
        );
    }

    public async down(queryRunner: QueryRunner): Promise<void> {
        await queryRunner.dropIndex('users', 'idx_users_parent_id');

        const table = await queryRunner.getTable('users');
        const foreignKey = table.foreignKeys.find((fk) =>
            fk.columnNames.includes('parent_id'),
        );
        await queryRunner.dropForeignKey('users', foreignKey);

        await queryRunner.dropColumn('users', 'parent_id');
        await queryRunner.dropColumn('users', 'is_child');
    }
}
