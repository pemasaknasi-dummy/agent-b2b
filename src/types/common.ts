import { BookingDetail } from "../pages/Booking/type";

export type StatusPublish = "draft" | "published" | "deleted";

export interface SelectOption {
  id: string;
  label: string;
}

export interface Payment {
  id: number;
  booking: BookingDetail;
  grossAmount: number;
  status: string;
  method: string;
  transactionId?: string;
  createdAt?: string;
  updatedAt?: string;
  tripTitle?: string;
  tripDescription?: string;
  tripPrice?: number;
  userName?: string;
  userEmail?: string;
  userPhone?: string;
  tripDate?: string;
  bookingCreatedAt?: string;
  slots?: number;
  sourceName?: string;
}

export interface Categories {
  items: {
    id: number;
    name: string;
  }[];
}
