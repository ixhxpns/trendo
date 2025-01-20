/**
 * Generate a random number between min and max.
 * @param min The minimum value.
 * @param max The maximum value.
 * @returns The generated number.
 */
export const randomNumberBetween = (min: number, max: number) =>
    Math.floor(Math.random() * (max - min + 1) + min);
