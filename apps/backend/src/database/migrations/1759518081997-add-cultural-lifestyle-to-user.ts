import {
    TableColumn,
    type MigrationInterface,
    type QueryRunner,
} from 'typeorm';

export class AddCulturalLifestyleToUser1759518081997
    implements MigrationInterface
{
    public async up(queryRunner: QueryRunner): Promise<void> {
        await queryRunner.addColumns('users', [
            new TableColumn({
                name: 'lifestyle',
                type: 'varchar',
                isNullable: true,
            }),
            new TableColumn({
                name: 'cultural',
                type: 'varchar',
                isNullable: true,
            }),
        ]);
    }

    public async down(queryRunner: QueryRunner): Promise<void> {
        await queryRunner.dropColumns('users', ['lifestyle', 'cultural']);
    }
}
