import { Decimal } from 'decimal.js';

/**
 * Add two numbers
 * @param {number|string} a
 * @param {number|string} b
 * @returns {number|string}
 */
export const add = (a: number | string, b: number | string): string =>
    new Decimal(a).plus(b).toString();

/**
 * Subtract two numbers
 * @param {number|string} a
 * @param {number|string} b
 * @returns {number|string}
 */
export const subtract = (a: number | string, b: number | string): string =>
    new Decimal(a).minus(b).toString();

/**
 * Multiply two numbers
 * @param {number|string} a
 * @param {number|string} b
 * @returns {number|string}
 */
export const multiply = (a: number | string, b: number | string): string =>
    new Decimal(a).times(b).toString();

/**
 * Divide two numbers
 * @param {number|string} a
 * @param {number|string} b
 * @returns {number|string}
 */
export const divide = (a: number | string, b: number | string): string =>
    new Decimal(a).dividedBy(b).toString();

/**
 * Check if more than
 * @param {number|string} a
 * @param {number|string} b
 * @returns {boolean}
 */
export const moreThan = (a: number | string, b: number | string): boolean =>
    new Decimal(a).greaterThan(b);

/**
 * Check if less than
 * @param {number|string} a
 * @param {number|string} b
 * @returns {boolean}
 */
export const lessThan = (a: number | string, b: number | string): boolean =>
    new Decimal(a).lessThan(b);

/**
 * Check if equal
 * @param {number|string} a
 * @param {number|string} b
 * @returns {boolean}
 */
export const equal = (a: number | string, b: number | string): boolean =>
    new Decimal(a).equals(b);
