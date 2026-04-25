import {
    TableColumn,
    type MigrationInterface,
    type QueryRunner,
} from 'typeorm';

export class AddHeightphotoToUser1759761086820 implements MigrationInterface {
    public async up(queryRunner: QueryRunner): Promise<void> {
        await queryRunner.addColumn(
            'users',
            new TableColumn({
                name: 'full_height_photo',
                type: 'varchar',
                isNullable: true,
            }),
        );
    }

    public async down(queryRunner: QueryRunner): Promise<void> {
        await queryRunner.dropColumn('users', 'full_height_photo');
    }
}
