import type { MigrationInterface, QueryRunner } from 'typeorm';

export class UpdateDefaultItemsTableMakeDescriptionTextType1747668546519
    implements MigrationInterface
{
    public async up(queryRunner: QueryRunner): Promise<void> {
        await queryRunner.query(
            'ALTER TABLE "default_items" ALTER COLUMN "description" TYPE text',
        );
    }

    public async down(queryRunner: QueryRunner): Promise<void> {
        await queryRunner.query(
            'ALTER TABLE "default_items" ALTER COLUMN "description" TYPE varchar',
        );
    }
}
