import { customAlphabet } from 'nanoid';

export const numericNanoid = customAlphabet('0123456789', 6);

export const alphaNanoid = customAlphabet(
    'abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ',
    6,
);

export const alphanumericNanoid = customAlphabet(
    '0123456789abcdefghijklmnopqrstuvwxyz',
    6,
);
