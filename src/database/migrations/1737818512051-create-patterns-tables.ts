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
                        name: 'image_url',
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

        const endpoint = process.env.AWS_ENDPOINT ?? 'http://localhost:9000';
        const bucket = process.env.AWS_BUCKET ?? 'my-bucket';
        await queryRunner.manager
            .createQueryBuilder()
            .insert()
            .into('patterns')
            .values([
                {
                    name: 'Solid',
                    imageUrl: `${endpoint}${bucket}/patterns/solid.png`,
                },
                {
                    name: 'Stripes',
                    imageUrl: `${endpoint}${bucket}/patterns/stripes.png`,
                },
                {
                    name: 'Polka Dots',
                    imageUrl: `${endpoint}${bucket}/patterns/polka.png`,
                },
                {
                    name: 'Floral',
                    imageUrl: `${endpoint}${bucket}/patterns/floral.png`,
                },
                {
                    name: 'Plaid',
                    imageUrl: `${endpoint}${bucket}/patterns/plaid.png`,
                },
                {
                    name: 'Herringbone',
                    imageUrl: `${endpoint}${bucket}/patterns/herringbone.png`,
                },
                {
                    name: 'Chevron',
                    imageUrl: `${endpoint}${bucket}/patterns/chevron.png`,
                },
                {
                    name: 'Tie-Dye',
                    imageUrl: `${endpoint}${bucket}/patterns/tie_dye.png`,
                },
                {
                    name: 'Leopard',
                    imageUrl: `${endpoint}${bucket}/patterns/leopard.png`,
                },
                {
                    name: 'Checker',
                    imageUrl: `${endpoint}${bucket}/patterns/checker.png`,
                },
                {
                    name: 'Zebra',
                    imageUrl: `${endpoint}${bucket}/patterns/zebra.png`,
                },
                {
                    name: 'Cow',
                    imageUrl: `${endpoint}${bucket}/patterns/cow.png`,
                },

                {
                    name: 'Snake',
                    imageUrl: `${endpoint}${bucket}/patterns/snake.png`,
                },
                {
                    name: 'Paisley',
                    imageUrl: `${endpoint}${bucket}/patterns/paisley.png`,
                },
                {
                    name: 'Other',
                    imageUrl: '',
                },
            ])
            .execute();
    }

    public async down(queryRunner: QueryRunner): Promise<void> {
        await queryRunner.dropTable('patterns_users');
        await queryRunner.dropTable('patterns');
    }
}
