import {
    Table,
    TableColumn,
    TableForeignKey,
    TableIndex,
    type MigrationInterface,
    type QueryRunner,
} from 'typeorm';

export class CreateBodyMeasurementsTable1737378645664
    implements MigrationInterface
{
    public async up(queryRunner: QueryRunner): Promise<void> {
        await queryRunner.createTable(
            new Table({
                name: 'body_measurements',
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
                        isUnique: true,
                    }),
                    new TableColumn({
                        name: 'height',
                        type: 'NUMERIC(5, 2)',
                        isNullable: false,
                    }),
                    new TableColumn({
                        name: 'weight',
                        type: 'NUMERIC(5, 2)',
                        isNullable: true,
                    }),
                    new TableColumn({
                        name: 'chest',
                        type: 'NUMERIC(5, 2)',
                        isNullable: true,
                    }),
                    new TableColumn({
                        name: 'waist',
                        type: 'NUMERIC(5, 2)',
                        isNullable: true,
                    }),
                    new TableColumn({
                        name: 'hips',
                        type: 'NUMERIC(5, 2)',
                        isNullable: true,
                    }),
                    new TableColumn({
                        name: 'shoe_size',
                        type: 'NUMERIC(4, 1)',
                        isNullable: true,
                    }),
                    new TableColumn({
                        name: 'clothing_size',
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
                ],
                indices: [
                    new TableIndex({
                        name: 'idx_body_measurements_user_id',
                        columnNames: ['user_id'],
                    }),
                ],
            }),
        );
    }

    public async down(queryRunner: QueryRunner): Promise<void> {
        await queryRunner.dropTable('body_measurements');
    }
}
