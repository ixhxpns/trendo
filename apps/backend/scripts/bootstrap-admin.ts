/**
 * One-shot CLI: bootstrap a real admin user.
 *
 * Run via ECS exec after a fresh deploy:
 *   TASK=$(aws ecs list-tasks --cluster trendo-cluster --service-name trendo-backend \
 *     --profile trendo --region eu-west-1 --query 'taskArns[0]' --output text)
 *   aws ecs execute-command --cluster trendo-cluster --task $TASK \
 *     --container backend --interactive \
 *     --command "node dist/scripts/bootstrap-admin.js admin@trendo.fashion"
 *
 * Generates a strong random password, creates the user, prints the password ONCE.
 */
import { randomBytes } from 'node:crypto';
import { NestFactory } from '@nestjs/core';
import { Repository } from 'typeorm';
import { getRepositoryToken } from '@nestjs/typeorm';

import { AppModule } from '../src/application/app.module';
import { User } from '../src/application/modules/user/models/user.model';

function generatePassword(length = 24): string {
    return randomBytes(length).toString('base64url').slice(0, length);
}

async function main() {
    const email = process.argv[2];
    if (!email || !email.includes('@')) {
        console.error('Usage: node bootstrap-admin.js <email>');
        process.exit(1);
    }

    const app = await NestFactory.createApplicationContext(AppModule);
    const userRepo = app.get<Repository<User>>(getRepositoryToken(User));

    const existing = await userRepo.findOne({ where: { email } });
    if (existing) {
        console.error(`User ${email} already exists — refusing to recreate.`);
        process.exit(2);
    }

    const password = generatePassword(24);
    const user = userRepo.create({
        email,
        password,
        name: 'admin',
        lastName: 'admin',
        verified: true,
        efaEnabled: false,
    });
    await userRepo.save(user);

    console.log('=== ADMIN BOOTSTRAPPED ===');
    console.log(`Email:    ${email}`);
    console.log(`Password: ${password}`);
    console.log('========================');
    console.log('Save this password NOW. It will not be shown again.');

    await app.close();
    process.exit(0);
}

main().catch((err) => {
    console.error(err);
    process.exit(1);
});
