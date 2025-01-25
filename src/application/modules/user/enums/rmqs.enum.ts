export enum RmqUserRequests {
    Create = 'user.create',
    CreateWithoutPassword = 'user.create.without.password',
    Delete = 'user.delete',
    Find = 'user.find',
    Get = 'user.get',
    Update = 'user.update',
    Save = 'user.save',
}

export enum RmqUserQueues {
    Create = 'user.create',
    CreateWithoutPassword = 'user.create.without.password',
    Delete = 'user.delete',
    Find = 'user.find',
    Get = 'user.get',
    Update = 'user.update',
    Save = 'user.save',
}

export enum RmqUserEvents {
    Created = 'user-created',
}
