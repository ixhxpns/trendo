export type SpamMailFilter =
    | 'all'
    | 'verified'
    | 'unverified'
    | 'activated'
    | 'unactivated'
    | 'premium'
    | 'airdrop'
    | 'test';

export class SpamMailRequest {
    filter: SpamMailFilter;

    subject: string;

    raw: string;
}
