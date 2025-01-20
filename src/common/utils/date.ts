import dayjs from 'dayjs';
import weekOfYear from 'dayjs/plugin/weekOfYear';

// Extend Day.js with the weekOfYear plugin
dayjs.extend(weekOfYear);

/**
 * Add days to date
 * @param {Date} date
 * @param {number} days
 * @returns {Date}
 */
export const addDays = (date: Date, days: number): Date =>
    dayjs(date).add(days, 'days').toDate();

/**
 * Calculate diff in weeks between two dates
 * @param {Date} dateFrom
 * @param {Date} dateTo
 * @returns {number}
 */
export const diffInWeeks = (dateFrom: Date, dateTo: Date): number =>
    dayjs(dateTo).diff(dateFrom, 'week');

/**
 * Parse date from year and week
 * @param {sting} date format YYYY-WW
 * @returns {Date}
 */
export const parseDateFromYearAndWeek = (date: string): Date => {
    const [year, week] = date.split('-').map(Number);

    return dayjs(`${year}-01-01`).week(week).toDate();
};

/**
 * Get week number from date
 * @param {Date} date
 * @returns {number}
 */
export const getWeekNumber = (date: Date): number => dayjs(date).week();

/**
 * Get current week
 * @returns {number}
 */
export const getCurrentWeek = (): number => getWeekNumber(new Date());

/**
 * Get current year
 * @returns {number}
 */
export const getCurrentYear = (): number => dayjs().year();
