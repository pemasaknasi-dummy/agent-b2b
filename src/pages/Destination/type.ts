import { Additional, AdditionalPrices } from "../Additional/type";

export interface CategoriesDestination {
  id: number;
  name: string;
}

export interface MeetingPoints {
  id: number | null;
  location: string;
  time: string;
  isActive?: boolean;
}

export interface DestinationMeetingPoint {
  id: number;
  destinationId: number;
  meetingPointId: number;
  time: string;
  isActive?: boolean;
  meetingPoint: MeetingPoints;
}

export interface MeetingPointParticipant {
  id: number;
  bookingId: number;
  destinationMeetingPointId: number;
  quantity: number;
  destinationMeetingPoint: DestinationMeetingPoint;
}

export interface DestinationList {
  id: number;
  title: string;
  description?: string | null;
  location?: string | null;

  additional_prices: AdditionalPrices[];

  createdAt: string;
  updatedAt: string;

  statusPublish?: string | null;

  categories: CategoriesDestination[];
  trips: { title: string }[];

  image?: string;
}

export interface DestinationDetail {
  id: number;
  title: string;
  subtitle?: string;
  description?: string;
  location?: string;
  image?: string;
  images?: string[];
  categories: CategoriesDestination[];
  additionals?: Additional[];
  additional_prices?: AdditionalPrices[];
  destinationMeetingPoints: DestinationMeetingPoint[];
  meetingPoints: MeetingPoints[];
  createdAt: string;
  updatedAt: string;
  statusPublish?: string;
}
