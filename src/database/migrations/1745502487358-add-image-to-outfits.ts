import {
    TableColumn,
    type MigrationInterface,
    type QueryRunner,
} from 'typeorm';

export class AddImageToOutfits1745502487358 implements MigrationInterface {
    public async up(queryRunner: QueryRunner): Promise<void> {
        await queryRunner.addColumn(
            'outfits',
            new TableColumn({
                name: 'image',
                type: 'varchar',
                isNullable: true,
            }),
        );
    }

    public async down(queryRunner: QueryRunner): Promise<void> {
        await queryRunner.dropColumn('outfits', 'image');
    }
}
