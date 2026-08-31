import { StatusPublish, SelectOption } from "../../types/common";

export interface Promo {
  id: number;
  bookings: number;
  name: string;
  code?: string;
  description?: string;
  quota?: number | null;
  used?: number;
  startDate?: Date | string;
  expiry?: Date | string;
  type?: SelectOption;
  discount?: number | null;
  image?: string;
  statusPublish?: StatusPublish;
  purchasePeriodFrom?: Date | string;
  purchasePeriodTo?: Date | string;
  usagePeriodFrom?: Date | string;
  usagePeriodTo?: Date | string;
  minimumPax?: number | null;
  quotaMinimum?: number | null;
  quotaMaximum?: number | null;
  quotaPerUser?: number | null;
  terms?: string;
  tripIds?: number[];
  trips?: Trip[];
  tripConfigs?: Record<number, TripConfig>;
  tripType?: "all" | "specific";
  totalBookings?: number;
  totalPax?: number;
  usagePerTrip?: PromoUsagePerTrip[];
  // Global promo fields
  isGlobalPromo?: boolean;
  globalDiscountMode?: "percentage" | "fix-amount";
  globalDiscountValue?: number;
  globalMaximumDiscount?: number;
  globalQuotaType?: "booking" | "participant";
}

export interface PromoUsagePerTrip {
  tripId: number;
  tripTitle: string;
  bookingCount: number;
  paxCount: number;
  quota?: number;
  quotaMaximum?: number | null;
  dailyUsage?: DailyUsage[];
  androidCount?: number;
  iosCount?: number;
  agentCount?: number;
  avgOrderValue?: number;
}

export interface DailyUsage {
  tripDateId: number | null;
  date: string | null;
  bookingCount: number;
  paxCount: number;
}

interface Trip {
  quotaMaximum?: number | null;
  trip: {
    id: number;
    title: string;
    destinations: string[];
  }
}

interface TripConfig {
  tripId: number;
  dateRuleType: DateRuleType;
  selectedSpecificDates: Date[];
  weeklyDays: number[];
  monthlyMonths: number[];
  discountMode: DiscountMode;
  discountValue: number;
  maximumDiscount?: number;
  calendarMonth?: Date;
  // Cashback fields
  cashbackType?: "percentage" | "fixed";
  cashbackPercentage?: number;
  cashbackFixedAmount?: number;
  cashbackMaximumCap?: number;
  cashbackDistribution?: "single_voucher" | "splitted_voucher";
}

type DateRuleType = "apply-period" | "specific-dates" | "weekly-rule" | "monthly-rule";
type DiscountMode = "percentage" | "fix-amount";

export interface FormPromo {
  name: string;
  code?: string;
  description?: string;
  quota?: number | null;
  used?: number;
  startDate?: Date | string;
  expiry?: Date | string;
  type?: SelectOption;
  discount?: number | null;
  image?: string;
  statusPublish?: StatusPublish;
  purchasePeriodFrom?: Date | string;
  purchasePeriodTo?: Date | string;
  usagePeriodFrom?: Date | string;
  usagePeriodTo?: Date | string;
  minimumPax?: number | null;
  quotaMinimum?: number | null;
  quotaMaximum?: number | null;
  quotaPerUser?: number | null;
  terms?: string;
  tripIds?: number[];
  trips?: Trip[];
  tripConfigs?: Record<number, TripConfig>;
  tripType?: "all" | "specific";
  // Global promo fields
  isGlobalPromo?: boolean;
  globalDiscountMode?: "percentage" | "fix-amount";
  globalDiscountValue?: number;
  globalMaximumDiscount?: number;
  globalQuotaType?: "booking" | "participant";
}