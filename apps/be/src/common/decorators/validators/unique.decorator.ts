import type {
    ValidationArguments,
    ValidationOptions,
    ValidatorConstraintInterface,
} from 'class-validator';
import { registerDecorator, ValidatorConstraint } from 'class-validator';
import type { BaseEntity } from 'typeorm';

export interface IUniqueConstraintOptions {
    entity: typeof BaseEntity;
    property?: string;
}

@ValidatorConstraint({ name: 'Unique', async: true })
export class UniqueConstraint implements ValidatorConstraintInterface {
    validate(value: unknown, args: ValidationArguments) {
        if (!value) {
            return false;
        }

        const [entity, property] = args.constraints as [
            typeof BaseEntity,
            string,
        ];

        return entity
            .findOne({ where: { [property]: value } })
            .then((result) => Boolean(!result));
    }

    defaultMessage(validationArguments?: ValidationArguments): string {
        return `${validationArguments.property} already exists on ${validationArguments.constraints[0].name} table`;
    }
}

/**
 * Декоратор на проверку уникальности сущности в базе данных.
 */
export function Unique(
    existsOptions: IUniqueConstraintOptions,
    validationOptions?: ValidationOptions,
) {
    return (object: unknown, propertyName: string) => {
        registerDecorator({
            target: object.constructor,
            propertyName,
            options: validationOptions,
            constraints: [
                existsOptions.entity,
                existsOptions.property ?? propertyName,
            ],
            validator: UniqueConstraint,
        });
    };
}
