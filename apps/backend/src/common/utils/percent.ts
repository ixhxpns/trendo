import { divide, multiply } from './math';

/**
 * Transform number to percent
 * @param {number} value - Value
 * @returns {number} Percent
 */
export const toPercent = (value: number) =>
    Math.trunc(Number(multiply(value, 1e2)));

/**
 * Transform percent to number
 * @param {number} value - Value
 * @returns {number} Number
 */
export const fromPercent = (value: number) =>
    Number.parseFloat(divide(value, 1e2));

/**
 * Calculate the number of percent
 * @param {number} amount
 * @param {number} percent
 * @param {number} [precision=2]
 * @returns {number} Percent amount
 */
export const calculatePercent = (
    amount: number | string,
    percent: number | string,
): string =>
    Math.floor(
        Number(multiply(amount, divide(percent, toPercent(100)))),
    ).toString();

/**
 * Calculate the percent of number
 * @param {number} max
 * @param {number} current
 * @returns {number} percent
 */
export const calculatePercentOfNumber = (
    max: number | string,
    current: number | string,
): string => divide(multiply(current, 100), max);
