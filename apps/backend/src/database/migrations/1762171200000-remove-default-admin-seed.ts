import type { MigrationInterface, QueryRunner } from 'typeorm';

/**
 * Remove the default `admin@gmail.com` / `admin123!` user that
 * was auto-seeded on every fresh boot by the supplier's
 * `OnApplicationBootstrap` hook (now removed). See issue #5.
 *
 * Down() is intentionally a no-op — we never want to restore a
 * known-bad credential.
 */
export class RemoveDefaultAdminSeed1762171200000
    implements MigrationInterface
{
    public async up(queryRunner: QueryRunner): Promise<void> {
        await queryRunner.query(
            `DELETE FROM users WHERE email = 'admin@gmail.com'`,
        );
    }

    public async down(): Promise<void> {
        // intentionally empty — never restore the bad seed
    }
}
