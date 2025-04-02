import {
    Table,
    TableColumn,
    TableForeignKey,
    TableIndex,
    type MigrationInterface,
    type QueryRunner,
} from 'typeorm';

import { Occasion } from '@/application/modules/occasion/models/occasion.model';

export class CreateOccasionPreferencesTables1737397412862
    implements MigrationInterface
{
    public async up(queryRunner: QueryRunner): Promise<void> {
        await queryRunner.createTable(
            new Table({
                name: 'occasions',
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
                        name: 'description',
                        type: 'varchar',
                        isNullable: false,
                    }),
                    new TableColumn({
                        name: 'image_url',
                        type: 'varchar',
                        isNullable: true,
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
                name: 'occasions_users',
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
                        name: 'occasion_id',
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
                        columnNames: ['occasion_id'],
                        referencedColumnNames: ['id'],
                        referencedTableName: 'occasions',
                        onDelete: 'CASCADE',
                    }),
                ],
                indices: [
                    new TableIndex({
                        name: 'idx_occasion_preferences_user_id',
                        columnNames: ['user_id'],
                    }),
                    new TableIndex({
                        name: 'idx_occasion_preferences_occasion_id',
                        columnNames: ['occasion_id'],
                    }),
                ],
            }),
        );

        const endpoint = process.env.AWS_ENDPOINT ?? 'http://localhost:9000/';
        const bucket = process.env.AWS_BUCKET ?? 'my-bucket';
        await queryRunner.manager
            .createQueryBuilder()
            .insert()
            .into(Occasion)
            .values([
                {
                    name: 'Casual',
                    description: 'everyday wear, errands, brunch',
                    imageUrl: `${endpoint}${bucket}/occasions/casual.svg`,
                },
                {
                    name: 'Work',
                    description: 'office, meetings, business casual',
                    imageUrl: `${endpoint}${bucket}/occasions/work.svg`,
                },
                {
                    name: 'Study',
                    description: 'school, library',
                    imageUrl: `${endpoint}${bucket}/occasions/study.svg`,
                },
                {
                    name: 'Party',
                    description: 'night out, house party, club',
                    imageUrl: `${endpoint}${bucket}/occasions/party.svg`,
                },
                {
                    name: 'Special Event',
                    description: 'birthdays, graduations',
                    imageUrl: `${endpoint}${bucket}/occasions/special_event.svg`,
                },
                {
                    name: 'Sporty',
                    description: 'gym, yoga, outdoor activities',
                    imageUrl: `${endpoint}${bucket}/occasions/sporty.svg`,
                },
                {
                    name: 'Travel',
                    description: 'airport, vacation, sightseeing',
                    imageUrl: `${endpoint}${bucket}/occasions/travel.svg`,
                },
            ])
            .execute();
    }

    public async down(queryRunner: QueryRunner): Promise<void> {
        await queryRunner.dropTable('occasions_users');
        await queryRunner.dropTable('occasions');
    }
}
