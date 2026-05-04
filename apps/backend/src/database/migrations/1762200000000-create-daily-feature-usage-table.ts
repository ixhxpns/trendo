import {
    Table,
    TableForeignKey,
    TableIndex,
    type MigrationInterface,
    type QueryRunner,
} from 'typeorm';

export class CreateDailyFeatureUsageTable1762200000000
    implements MigrationInterface
{
    public async up(queryRunner: QueryRunner): Promise<void> {
        await queryRunner.createTable(
            new Table({
                name: 'daily_feature_usage',
                columns: [
                    {
                        name: 'id',
                        type: 'int',
                        isPrimary: true,
                        isGenerated: true,
                        generationStrategy: 'increment',
                    },
                    {
                        name: 'user_id',
                        type: 'int',
                        isNullable: false,
                    },
                    {
                        name: 'resource',
                        type: 'varchar',
                        isNullable: false,
                    },
                    {
                        name: 'usage_date',
                        type: 'date',
                        isNullable: false,
                    },
                    {
                        name: 'used_count',
                        type: 'int',
                        default: 0,
                    },
                    {
                        name: 'created_at',
                        type: 'timestamp',
                        default: 'CURRENT_TIMESTAMP',
                    },
                    {
                        name: 'updated_at',
                        type: 'timestamp',
                        default: 'CURRENT_TIMESTAMP',
                        onUpdate: 'CURRENT_TIMESTAMP',
                    },
                ],
            }),
            true,
        );

        await queryRunner.createForeignKey(
            'daily_feature_usage',
            new TableForeignKey({
                columnNames: ['user_id'],
                referencedTableName: 'users',
                referencedColumnNames: ['id'],
                onDelete: 'CASCADE',
            }),
        );

        await queryRunner.createIndex(
            'daily_feature_usage',
            new TableIndex({
                name: 'idx_daily_feature_usage_user_resource_date',
                columnNames: ['user_id', 'resource', 'usage_date'],
                isUnique: true,
            }),
        );
    }

    public async down(queryRunner: QueryRunner): Promise<void> {
        await queryRunner.dropTable('daily_feature_usage');
    }
}
