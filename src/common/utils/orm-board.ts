import type { Repository, SelectQueryBuilder } from 'typeorm';

import type { AbstractEntity } from '../models/abstract.entity';

import { getWeekNumber } from './date';

export type Range = 'day' | 'week' | 'month';

export interface IBoard {
    date: string;
    amount: number;
}

/**
 * Return the date format based on the range
 *
 * @param range - The range
 * @returns {string} - The date format
 */
export function dateFormat(range: Range) {
    switch (range) {
        case 'day':
            return 'YYYY-MM-DD';
        case 'week':
            return 'YYYY-WW';
        case 'month':
            return 'YYYY-MM';
    }
}

/**
 * Return the limit based on the range
 *
 * @param range - The range
 * @returns {number} - The limit
 */
export function limitByRange(range: Range) {
    switch (range) {
        case 'day':
            return 7;
        case 'week':
            return 7;
        case 'month':
            return 7;
    }
}

/**
 * Return date based on the range
 *
 * @param range - The range
 * @returns {Date} - The date
 */
export function dateByRange(range: Range) {
    const date = new Date();
    const limit = limitByRange(range);

    switch (range) {
        case 'day':
            return new Date(date.setDate(date.getDate() - limit));
        case 'week':
            return new Date(date.setDate(date.getDate() - 7 * limit));
        case 'month':
            return new Date(date.setMonth(date.getMonth() - limit));
    }
}

/**
 * Day iteration based on the range
 *
 * @param range - The range
 * @returns {number} - timestamp range
 */
export function dayIteration(range: Range) {
    switch (range) {
        case 'day':
            return 1000 * 60 * 60 * 24;
        case 'week':
            return 1000 * 60 * 60 * 24 * 7;
        case 'month':
            return 1000 * 60 * 60 * 24 * 30;
    }
}

/**
 * Date to format based on the range
 *
 * @param {Date} date - The date
 * @param {Range} range - The range
 * @returns {string} - The formatted date
 */
export function dateToFormat(date: Date, range: Range) {
    switch (range) {
        case 'day':
            return `${date.getFullYear()}-${String(
                date.getMonth() + 1,
            ).padStart(2, '0')}-${String(date.getDate()).padStart(2, '0')}`;
        case 'week':
            return `${date.getFullYear()}-${getWeekNumber(date)}`;
        case 'month':
            return `${date.getFullYear()}-${date.getMonth() + 1}`;
    }
}

/**
 * Return array of dates based on the range
 *
 * @param range - The range
 * @returns {string[]} - The dates
 */
export function datesByRange(range: Range) {
    const dates = [];
    const date = new Date();
    const limit = limitByRange(range);
    const iterator = dayIteration(range);

    for (let i = 0; i < limit; i++) {
        const iDate = new Date(date.getTime() - i * iterator);
        dates.push(dateToFormat(iDate, range));
    }

    return dates;
}

/**
 * Return the limit based on the range
 *
 * @param range - The range
 * @returns {number} - The limit
 */
export function boardBuilder<E extends AbstractEntity>(
    repository: Repository<E>,
    range: Range,
    selector: string,
) {
    const limit = limitByRange(range);
    const format = dateFormat(range);
    const date = dateByRange(range);

    return repository
        .createQueryBuilder()
        .select(`to_char(created_at, '${format}')`, 'date')
        .addSelect(`MAX(${selector})`, 'amount')
        .where('created_at > :date', {
            date,
        })
        .groupBy('date')
        .orderBy('date', 'DESC')
        .limit(limit);
}

/**
 * Return the limit based on the range
 *
 * @param range - The range
 * @returns {number} - The limit
 */
export async function boardExecuter<E extends AbstractEntity>(
    query: SelectQueryBuilder<E>,
    range: Range,
) {
    const board = await query.getRawMany<IBoard>();
    const dates = datesByRange(range);

    return dates.map((date) => {
        const item = board.find((i) => i.date === date);

        return {
            date,
            amount: item ? Number(item.amount) : 0,
        };
    });
}
