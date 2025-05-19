import type { MigrationInterface, QueryRunner } from 'typeorm';

export class UpdateItemsTableMakeDescriptionTextType1747668166230
    implements MigrationInterface
{
    public async up(queryRunner: QueryRunner): Promise<void> {
        await queryRunner.query(
            'ALTER TABLE "items" ALTER COLUMN "description" TYPE text',
        );
    }

    public async down(queryRunner: QueryRunner): Promise<void> {
        await queryRunner.query(
            'ALTER TABLE "items" ALTER COLUMN "description" TYPE varchar',
        );
    }
}
