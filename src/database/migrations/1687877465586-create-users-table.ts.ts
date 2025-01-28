import type { MigrationInterface, QueryRunner } from 'typeorm';
import { Table, TableColumn } from 'typeorm';

import { BodyShape } from '@/application/modules/user/enums/body.shape.enum';

export class CreateUsersTable1687877465586 implements MigrationInterface {
    public async up(queryRunner: QueryRunner): Promise<void> {
        await queryRunner.createTable(
            new Table({
                name: 'users',
                columns: [
                    new TableColumn({
                        name: 'id',
                        type: 'int',
                        isPrimary: true,
                        isGenerated: true,
                        generationStrategy: 'increment',
                    }),
                    new TableColumn({
                        name: 'full_name',
                        type: 'varchar',
                        isNullable: true,
                    }),
                    new TableColumn({
                        name: 'username',
                        type: 'varchar',
                        isNullable: true,
                    }),
                    new TableColumn({
                        name: 'email',
                        type: 'varchar',
                        isUnique: true,
                    }),
                    new TableColumn({
                        name: 'password',
                        type: 'varchar',
                        isNullable: true,
                    }),
                    new TableColumn({
                        name: 'body_shape',
                        type: 'varchar',
                        default: `'${BodyShape.NotSpecified}'`,
                        isNullable: true,
                    }),
                    new TableColumn({
                        name: 'gender',
                        type: 'varchar',
                        isNullable: true,
                    }),
                    new TableColumn({
                        name: 'style_goal',
                        type: 'varchar',
                        isNullable: true,
                    }),
                    new TableColumn({
                        name: 'brand',
                        type: 'varchar',
                        isNullable: true,
                    }),
                    new TableColumn({
                        name: 'profile_image',
                        type: 'varchar',
                        isNullable: true,
                    }),
                    new TableColumn({
                        name: 'phone',
                        type: 'varchar',
                        length: '20',
                        isUnique: true,
                        isNullable: true,
                    }),
                    new TableColumn({
                        name: 'language',
                        type: 'varchar',
                        length: '20',
                        isNullable: true,
                    }),
                    new TableColumn({
                        name: 'currency',
                        type: 'varchar',
                        length: '20',
                        isNullable: true,
                    }),
                    new TableColumn({
                        name: 'verified',
                        type: 'boolean',
                        default: false,
                    }),
                    new TableColumn({
                        name: 'efa_enabled',
                        type: 'boolean',
                        default: true,
                    }),
                    new TableColumn({
                        name: 'signup_provider',
                        type: 'varchar',
                        default: "'local'",
                        isNullable: false,
                    }),
                    new TableColumn({
                        name: 'birth_date',
                        type: 'timestamp',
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
    }

    public async down(queryRunner: QueryRunner): Promise<void> {
        await queryRunner.dropTable('users');
    }
}
