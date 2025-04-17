import {
    Table,
    TableColumn,
    TableForeignKey,
    TableIndex,
    type MigrationInterface,
    type QueryRunner,
} from 'typeorm';

import { Subscription } from '@/application/modules/subscription/models/subscription.model';

export class CreateSubscriptionsTables1743771213438
    implements MigrationInterface
{
    public async up(queryRunner: QueryRunner): Promise<void> {
        await queryRunner.createTable(
            new Table({
                name: 'subscriptions',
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
                        name: 'platform',
                        type: 'varchar',
                        isNullable: false,
                    }),
                    new TableColumn({
                        name: 'sku',
                        type: 'varchar',
                        isNullable: false,
                    }),
                    new TableColumn({
                        name: 'price',
                        type: 'numeric',
                        isNullable: true,
                    }),
                    new TableColumn({
                        name: 'description',
                        type: 'text',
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
                indices: [
                    new TableIndex({
                        name: 'idx_subscriptions_name',
                        columnNames: ['name'],
                    }),
                    new TableIndex({
                        name: 'idx_subscriptions_platform',
                        columnNames: ['platform'],
                    }),
                    new TableIndex({
                        name: 'idx_subscriptions_sku',
                        columnNames: ['sku'],
                    }),
                ],
            }),
        );
        await queryRunner.createTable(
            new Table({
                name: 'subscriptions_users',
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
                        name: 'subscription_id',
                        type: 'int',
                        isNullable: false,
                    }),
                    new TableColumn({
                        name: 'purchase_token',
                        type: 'text',
                        isNullable: true,
                    }),
                    new TableColumn({
                        name: 'expiration_date',
                        type: 'timestamp',
                        isNullable: true,
                    }),
                    new TableColumn({
                        name: 'is_active',
                        type: 'boolean',
                        default: false,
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
                        columnNames: ['subscription_id'],
                        referencedColumnNames: ['id'],
                        referencedTableName: 'subscriptions',
                        onDelete: 'CASCADE',
                    }),
                ],
                indices: [
                    new TableIndex({
                        name: 'idx_subscriptions_users_user_id',
                        columnNames: ['user_id'],
                    }),
                    new TableIndex({
                        name: 'idx_subscriptions_users_subscription_id',
                        columnNames: ['subscription_id'],
                    }),
                ],
            }),
        );

        await queryRunner.manager
            .createQueryBuilder()
            .insert()
            .into(Subscription)
            .values([
                {
                    name: 'Premium',
                    platform: 'google',
                    sku: 'com.myapp.premium.android',
                    price: 9.99,
                    description: 'Premium plan for Google Play',
                },
                {
                    name: 'Premium',
                    platform: 'apple',
                    sku: 'com.myapp.premium.ios',
                    price: 9.99,
                    description: 'Premium plan for Apple Store',
                },
            ])
            .execute();
    }

    public async down(queryRunner: QueryRunner): Promise<void> {
        await queryRunner.dropTable('subscriptions_users');
        await queryRunner.dropTable('subscriptions');
    }
}
