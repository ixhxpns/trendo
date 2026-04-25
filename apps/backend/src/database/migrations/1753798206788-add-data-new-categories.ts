import type { MigrationInterface, QueryRunner } from 'typeorm';

import { Category } from '@/application/modules/category/models/category.model';
import { Subcategory } from '@/application/modules/subcategory/models/subcategory.model';

export class AddDataNewCategories1753798206788 implements MigrationInterface {
    public async up(queryRunner: QueryRunner): Promise<void> {
        const jewelryCategory = await queryRunner.manager.save(Category, {
            name: 'Jewelry',
            supercategory: { id: 5 }, // Accessories is already exist
        });

        await queryRunner.manager.save(Subcategory, [
            { name: 'Necklaces', category: { id: jewelryCategory.id } },
            { name: 'Earrings', category: { id: jewelryCategory.id } },
            { name: 'Bracelets', category: { id: jewelryCategory.id } },
            { name: 'Rings', category: { id: jewelryCategory.id } },
            { name: 'Brooches & Pins', category: { id: jewelryCategory.id } },
        ]);
    }

    public async down(queryRunner: QueryRunner): Promise<void> {
        const jewelryCategory = await queryRunner.manager.findOne(Category, {
            where: { name: 'Jewelry', supercategory: { id: 5 } },
        });

        if (jewelryCategory) {
            await queryRunner.manager.delete(Subcategory, {
                category: { id: jewelryCategory.id },
            });
            await queryRunner.manager.delete(Category, {
                id: jewelryCategory.id,
            });
        }
    }
}
