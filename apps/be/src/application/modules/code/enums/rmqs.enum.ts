export enum RmqCodeQueues {
    Forgot = 'code.forgot',
    Verify = 'code.verify',
    Get = 'code.get',
}

export enum RmqCodeRequests {
    Create = 'code.create',
    Get = 'code.get',
}

export enum RmqCodeEvents {
    Created = 'code-created',
    Verified = 'code-verified',
}
