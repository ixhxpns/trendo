import {
    Table,
    TableColumn,
    TableForeignKey,
    TableIndex,
    type MigrationInterface,
    type QueryRunner,
} from 'typeorm';

export class CreatePatternsTables1737818512051 implements MigrationInterface {
    public async up(queryRunner: QueryRunner): Promise<void> {
        await queryRunner.createTable(
            new Table({
                name: 'patterns',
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
                name: 'patterns_users',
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
                        name: 'pattern_id',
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
                        columnNames: ['pattern_id'],
                        referencedColumnNames: ['id'],
                        referencedTableName: 'patterns',
                        onDelete: 'CASCADE',
                    }),
                ],
                indices: [
                    new TableIndex({
                        name: 'idx_patterns_user_id',
                        columnNames: ['user_id'],
                    }),
                    new TableIndex({
                        name: 'idx_patterns_pattern_id',
                        columnNames: ['pattern_id'],
                    }),
                ],
            }),
        );
        await queryRunner.manager
            .createQueryBuilder()
            .insert()
            .into('patterns')
            .values([
                { name: 'Solid' },
                { name: 'Stripes' },
                { name: 'Polka Dots' },
                { name: 'Floral' },
                { name: 'Plaid' },
                { name: 'Herringbone' },
                { name: 'Chevron' },
                { name: 'Ombre' },
                { name: 'Tie-Dye' },
                { name: 'Geometric' },
                { name: 'Checkerboard' },
                { name: 'Animal Print' },
                { name: 'Camouflage' },
                { name: 'Abstract' },
                { name: 'Paisley' },
                { name: 'Other' },
            ])
            .execute();
    }

    public async down(queryRunner: QueryRunner): Promise<void> {
        await queryRunner.dropTable('patterns_users');
        await queryRunner.dropTable('patterns');
    }
}
