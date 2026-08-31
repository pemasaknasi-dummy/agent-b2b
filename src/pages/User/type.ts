
export interface InternalUser {
    id: number
    name: string
    email: string
    photo?: string | null
    roleId: string
    role: {
        id: number
        name: string
    }
}