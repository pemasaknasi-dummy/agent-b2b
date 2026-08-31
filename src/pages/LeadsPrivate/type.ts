export interface LeadsPrivate {
  id: number;
  userId?: number
  name: string;
  email?: string;
  phone: string;
  destination: string;
  totalParticipant?: number;
  departDate: string;
  note?: string;
  createdAt: string
  updatedAt: string;
  days: number;
}
