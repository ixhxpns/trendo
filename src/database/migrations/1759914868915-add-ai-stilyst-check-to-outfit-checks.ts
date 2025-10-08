import { type MigrationInterface, type QueryRunner } from 'typeorm';

export class AddAiStilystCheckToOutfitChecks1759914447396
    implements MigrationInterface
{
    public async up(queryRunner: QueryRunner): Promise<void> {
        await queryRunner.query(`
            ALTER TABLE "outfit_checks"
            ADD COLUMN "ai_stilyst_check" jsonb NULL;
        `);
    }

    public async down(queryRunner: QueryRunner): Promise<void> {
        await queryRunner.query(`
            ALTER TABLE "outfit_checks"
            DROP COLUMN "ai_stilyst_check";
        `);
    }
}
