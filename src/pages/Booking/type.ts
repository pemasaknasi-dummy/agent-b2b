import { AdditionalOrders } from "../Additional/type";
import { XenditRawResponse } from "../../types/xendit";
import { Payment } from "../../types/common";
import { TripDetail } from "../Trip/type";
import { MeetingPointParticipant } from "../Destination/type";

// By ID
export interface BookingDetail {
  id: number;
  tripId: number;
  trip: TripDetail;
  tripDateId: number;
  tripDate: { status: string; date: string };
  departStatus: string
  statusId: number;
  sourceId: number;
  adminPaymentStatus: String | null;
  promoId: number | null;
  slots: number;
  additional_order: any[];
  orderId: string;
  totalPrice: number;
  paymentProof: any[] | null;
  createdAt: string;
  updatedAt: string;
  source: BookingSource;
  bookingParticipants: BookingParticipant[];
  meetingPointParticipants: MeetingPointParticipant[];
  payment: BookingPayment[];
  promoDiscountAmount: number;
  uniqueNumber: number | null;
  finalPrice?: number;
  orderDate?: Date | null;
  user: User;
  _count: {
    bookingParticipants: number
  }
}

export interface User {
  id: number;
  name: string;
  lastName: string | null;
  email: string;
  password: string;
  roleId: number;
  createdAt: string; // ISO date string
  updatedAt: string; // ISO date string
  noKtp: string;
  phone: string;
  gender: "Male" | "Female"; // tighten if these are the only valid values
  dateOfBirth: string; // ISO date string
  photo: string | null;
  isVerified: boolean;
  verificationCode: string | null;
  verificationExpires: string | null;
  isForgotPassword: boolean;
  refreshToken: string;
}

// ALL
export interface BookingList {
  id: number;
  tripId: number;
  tripDateId: number;
  userId: number | null;
  statusId: number;
  sourceId: number;
  promoId: number | null;
  slots: number;
  orderId: string;
  totalPrice: number;
  ordererEmail: string | null;
  isPicGoing: boolean | null;
  paymentProof: string[];
  additional_order: AdditionalOrders[];
  payment: Payment[];
  createdAt: string;
  updatedAt: string;
}

export interface BookingPayment {
  rawResponse: XenditRawResponse | null;
  status: string;
}

export interface BookingSource {
  id: number;
  name: string;
}

export interface BookingParticipant {
  id: number;
  bookingId: number;
  participantId: number;
  label: string;
  createdAt: string;
  updatedAt: string;
  participant: Participant[];
}

export interface Participant {
  id: number;
  name: string;
  email: string | null;
  createdAt: string;
  updatedAt: string;
  noKtp: string;
  phone: string;
  gender: string;
  dateOfBirth: string | null;
  photo: string | null;
}
