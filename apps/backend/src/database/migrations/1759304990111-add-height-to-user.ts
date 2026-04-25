import {
    TableColumn,
    type MigrationInterface,
    type QueryRunner,
} from 'typeorm';

export class AddHeightToUser1759304990111 implements MigrationInterface {
    public async up(queryRunner: QueryRunner): Promise<void> {
        await queryRunner.addColumn(
            'users',
            new TableColumn({
                name: 'height',
                type: 'varchar',
                isNullable: true,
            }),
        );
    }

    public async down(queryRunner: QueryRunner): Promise<void> {
        await queryRunner.dropColumn('users', 'height');
    }
}
