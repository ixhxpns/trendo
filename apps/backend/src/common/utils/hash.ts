import { compareSync, hashSync } from 'bcrypt';

/**
 * Hashes a string using bcrypt.
 * @param {String} str The string to hash.
 * @returns {String} The hashed string.
 */
export const hash = (str: string): string => hashSync(str, 10);

/**
 * Compares a string with a hashed string using bcrypt.
 * @param {String} str The string to compare.
 * @param {String} hashed The hashed string to compare.
 * @returns {Boolean} True if the strings match, false otherwise.
 */
export const compare = (str: string, hashed: string): boolean =>
    compareSync(str, hashed);
