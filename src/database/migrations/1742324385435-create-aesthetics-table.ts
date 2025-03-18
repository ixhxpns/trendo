import type { MigrationInterface, QueryRunner } from 'typeorm';
import { Table, TableColumn, TableForeignKey, TableIndex } from 'typeorm';

import { Aesthetic } from '@/application/modules/aesthetic/models/aesthetic.model';

export class CreateAestheticPreferencesTable1670000000000
    implements MigrationInterface
{
    public async up(queryRunner: QueryRunner): Promise<void> {
        await queryRunner.createTable(
            new Table({
                name: 'aesthetics',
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
                name: 'aesthetics_users',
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
                        name: 'aesthetic_id',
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
                        columnNames: ['aesthetic_id'],
                        referencedColumnNames: ['id'],
                        referencedTableName: 'aesthetics',
                        onDelete: 'CASCADE',
                    }),
                ],
                indices: [
                    new TableIndex({
                        name: 'idx_aesthetic_preferences_user_id',
                        columnNames: ['user_id'],
                    }),
                    new TableIndex({
                        name: 'idx_aesthetic_preferences_aesthetic_id',
                        columnNames: ['aesthetic_id'],
                    }),
                ],
            }),
        );

        const endpoint = process.env.AWS_ENDPOINT ?? 'http://localhost:9000';
        const bucket = process.env.AWS_BUCKET ?? 'my-bucket';

        await queryRunner.manager
            .createQueryBuilder()
            .insert()
            .into(Aesthetic)
            .values([
                {
                    name: 'Vintage',
                    imageUrl: `${endpoint}${bucket}/aesthetics/vintage.png`,
                },
                {
                    name: 'Acubi',
                    imageUrl: `${endpoint}${bucket}/aesthetics/acubi.png`,
                },
                {
                    name: 'Old money',
                    imageUrl: `${endpoint}${bucket}/aesthetics/old_money.png`,
                },
                {
                    name: 'Cottagecore',
                    imageUrl: `${endpoint}${bucket}/aesthetics/cottagecore.png`,
                },
                {
                    name: 'Dark Academia',
                    imageUrl: `${endpoint}${bucket}/aesthetics/dark_academia.png`,
                },
                {
                    name: 'Light Academia',
                    imageUrl: `${endpoint}${bucket}/aesthetics/light_academia.png`,
                },
                {
                    name: 'Fairycore',
                    imageUrl: `${endpoint}${bucket}/aesthetics/fairycore.png`,
                },
                {
                    name: 'Gothcore',
                    imageUrl: `${endpoint}${bucket}/aesthetics/gothcore.png`,
                },
                {
                    name: 'Early 2000s',
                    imageUrl: `${endpoint}${bucket}/aesthetics/early_2000s.png`,
                },
                {
                    name: 'E-girl',
                    imageUrl: `${endpoint}${bucket}/aesthetics/e_girl.png`,
                },
                {
                    name: 'Coquette',
                    imageUrl: `${endpoint}${bucket}/aesthetics/coquette.png`,
                },
                {
                    name: 'Skater',
                    imageUrl: `${endpoint}${bucket}/aesthetics/skater.png`,
                },
                {
                    name: 'Soft girl',
                    imageUrl: `${endpoint}${bucket}/aesthetics/soft_girl.png`,
                },
                {
                    name: 'Barbiecore',
                    imageUrl: `${endpoint}${bucket}/aesthetics/barbiecore.png`,
                },
                {
                    name: 'Grunge',
                    imageUrl: `${endpoint}${bucket}/aesthetics/grunge.png`,
                },
                {
                    name: 'Kawaii',
                    imageUrl: `${endpoint}${bucket}/aesthetics/kawaii.png`,
                },
            ])
            .execute();
    }

    public async down(queryRunner: QueryRunner): Promise<void> {
        await queryRunner.dropTable('aesthetics_users');
        await queryRunner.dropTable('aesthetics');
    }
}
