export interface IJwtPayload {
    email: string;
    efa: boolean;
    sub: number;
    [key: string]: unknown;
}

export interface IJwtAccessPayload extends IJwtPayload {
    type: 'access';
}

export interface IJwtRefreshPayload extends IJwtPayload {
    type: 'refresh';
}
