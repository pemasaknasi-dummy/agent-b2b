export interface Notification {
  id: number;
  referenceId: number;
  tripDateId: number;
  title: string;
  message: string;
  type: string;
  isRead: boolean;
  createdAt: string;
}
