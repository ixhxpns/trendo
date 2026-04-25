import type {
    ValidationArguments,
    ValidationOptions,
    ValidatorConstraintInterface,
} from 'class-validator';
import { registerDecorator, ValidatorConstraint } from 'class-validator';
import type { BaseEntity } from 'typeorm';

export interface IExistsConstraintOptions {
    entity: typeof BaseEntity;
    property?: string;
    transform?: boolean;
}

@ValidatorConstraint({ name: 'Exists', async: true })
export class ExistsConstraint implements ValidatorConstraintInterface {
    async validate(value: unknown, args: ValidationArguments) {
        if (!value) {
            return false;
        }

        if (typeof value !== 'number') {
            return false;
        }

        const [entity, property, willTransform] = args.constraints as [
            typeof BaseEntity,
            string,
            boolean,
        ];

        const result = await entity.findOne({ where: { [property]: value } });

        if (!result) {
            return false;
        }

        if (willTransform) {
            // eslint-disable-next-line dot-notation
            args.object[args.property] = result;
        }

        return true;
    }

    defaultMessage(validationArguments?: ValidationArguments): string {
        return `${validationArguments.property} not found on ${validationArguments.constraints[0].name} table`;
    }
}

/**
 * Декоратор на проверку наличия сущности в базе данных.
 */
export function Exists(
    existsOptions: IExistsConstraintOptions,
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
                existsOptions.transform ?? false,
            ],
            validator: ExistsConstraint,
        });
    };
}
