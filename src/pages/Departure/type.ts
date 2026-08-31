import { Crew } from "../Crew/type";
import { BookingDetail, BookingList } from "../Booking/type";
import { TripDetail } from "../Trip/type";

export interface TripSummary {
  id: number;
  title: string;
  promoPrice: string;
  type: string;
  days: number;
  destinations: {
    id: number;
    title: string;
  }[];
}

export interface DepartureList {
  id: number;
  tripId: number;
  quota: number;
  minimum: number;
  status: string;
  statusReason: string | null;
  documentationLink: string | null;
  departureType: string;
  trip: TripSummary;
  remaining: number;
  booked: number;
  crews: Crew[];
  bookings: BookingList[];
  date: string;
  statusUpdatedAt: string | null;
  createdAt: string;
  updateddAt: string;
  totalPayment: number;
}

export interface DepartureDetail {
  id: number;
  tripId: number;
  date: string;
  quota: number;
  minimum: number;
  status: string;
  statusReason: string | null;
  statusUpdatedAt: string | null;
  documentationLink: string[];
  departureType: string;
  createdAt: string;
  bookings: BookingDetail[];
  crews: Crew[];
  trip: TripDetail;
}