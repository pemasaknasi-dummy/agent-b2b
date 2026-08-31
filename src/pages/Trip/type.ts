import { StatusPublish } from "../../types/common";
import { DestinationDetail, CategoriesDestination } from "../Destination/type";

export interface AvailableDate {
  id: number;
  date: string;
  quota: number;
  minimum: number;
  remaining: number;
  status: string;
  price?: number | null;
}

export interface CategoriesTrip {
  id: number;
  name: string;
}

export interface Itinerary {
  activities: ItineraryActivity[];
}

export interface ItineraryActivity {
  time: string;
  activity: string;
}

export interface TripImageGroup {
  name: string;
  images: string[];
}

export interface TripAdditionals {
  id?: number;
  tripId?: number;
  additionalId: number;
  isRequired: boolean;
}

export interface TripDetail {
  id: number;
  title: string;
  subtitle: string | null;
  description: string;
  location: string;
  type: string;
  basePrice: number;
  price: number;
  promoPrice: number;
  otaPrice: number;
  agentPrice: number;
  agentCommissionPercentage?: number | null;
  marketplacePrice: number;
  days: number;
  rating: number;
  views: number;
  additionals?: TripAdditionals[];
  statusPublish: StatusPublish;
  shareCount: number;
  destinations: DestinationDetail[];
  images: TripImageGroup[];
  inclusions: string[];
  exclusions: string[];
  itineraries: Itinerary[];
  categories: CategoriesDestination[];
  sections: string[];
  availableDates: AvailableDate[];
  dateRangePrices?: Array<{
    from: string | null;
    to: string | null;
    price: number | null;
  }>;
  createdAt: string;
  updatedAt: string;
}

export interface TripCategory {
  id: number;
  name: string;
}

export interface TripDestination {
  id: number;
  title: string;
  location: string | null;
}

export interface TripList {
  id: number;
  title: string;
  subtitle?: string | null;
  location?: string | null;

  type?: string | null;

  basePrice?: string | number | null;
  price?: string | number | null;
  promoPrice?: string | number | null;
  otaPrice?: string | number | null;
  agentPrice?: string | number | null;
  agentCommissionPercentage?: number | null;
  marketplacePrice?: string | number | null;
  days?: number | null;
  image?: string | null;

  rating?: number | null;
  views?: number | null;
  shareCount?: number | null;

  sections?: string[];
  statusPublish?: StatusPublish;

  categories: CategoriesDestination[];
  destinations: DestinationDetail[];
}
