import type { MigrationInterface, QueryRunner } from 'typeorm';
import { TableColumn } from 'typeorm';

import { Aesthetic } from '@/application/modules/aesthetic/models/aesthetic.model';

export class UpdateAestheticsAddSex1753782635181 implements MigrationInterface {
    public async up(queryRunner: QueryRunner): Promise<void> {
        await queryRunner.query('DELETE FROM aesthetics_users');
        await queryRunner.query('DELETE FROM aesthetics');

        const hasSexColumn = await queryRunner.hasColumn('aesthetics', 'sex');

        if (!hasSexColumn) {
            await queryRunner.addColumn(
                'aesthetics',
                new TableColumn({
                    name: 'sex',
                    type: 'varchar',
                    isNullable: false,
                    default: "'woman'", // temp default
                }),
            );
        }

        const endpoint = process.env.S3_ENDPOINT ?? 'http://localhost:9000';
        const bucket = process.env.S3_BUCKET ?? 'my-bucket';
        const manStyles = [
            'Oversize',
            'Old Money',
            'Brutal',
            'Minimal',
            'English',
            'Casual',
            'Streetwear',
            'Avangard',
            'Business',
            'Sport',
        ];
        const womanStyles = [
            'English',
            'Safari',
            'Korean',
            'Avangard',
            'Preppy',
            'Vintage',
            'Boho',
            'Minimal',
            'Oversize',
            'Casual',
            'Business',
            'Romantic',
            'Sport',
            'Classic',
        ];
        const records = [
            ...manStyles.map((name) => ({
                name,
                sex: 'man',
                imageUrl: `${endpoint}${bucket}/aesthetics/${name
                    .toLowerCase()
                    .replace(/\s+/g, '_')}_man.jpg`,
            })),
            ...womanStyles.map((name) => ({
                name,
                sex: 'woman',
                imageUrl: `${endpoint}${bucket}/aesthetics/${name
                    .toLowerCase()
                    .replace(/\s+/g, '_')}_woman.jpg`,
            })),
        ];
        await queryRunner.manager
            .createQueryBuilder()
            .insert()
            .into(Aesthetic)
            .values(records)
            .execute();

        // delete temp default
        await queryRunner.changeColumn(
            'aesthetics',
            'sex',
            new TableColumn({
                name: 'sex',
                type: 'varchar',
                isNullable: false,
            }),
        );
    }

    public async down(queryRunner: QueryRunner): Promise<void> {
        await queryRunner.query('DELETE FROM aesthetics');
        await queryRunner.dropColumn('aesthetics', 'sex');
    }
}
