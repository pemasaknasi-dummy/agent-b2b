export interface BookingAgentSubmission {
  id: number;
  agentId: number;
  agent: {
    id: number;
    name: string;
  };
  tripId: number;
  trip: {
    id: number;
    title: string;
    days?: number;
    location?: string;
    destinations?: {
      id: number;
      title: string;
    }[];
    dpRepaymentDaysBefore?: number;
  } | null;
  meetingPoints?: {
    id: number;
    location: string;
    time: string;
    quantity: number;
  }[];
  tripDateId: number | null;
  tripDate: {
    id: number;
    date: string;
    status?: string | null;
    quota?: number;
    booked?: number;
    isGuarantee?: boolean;
  } | null;
  payload: {
    slots: number;
    participants: {
      name: string;
      phone: string;
      email?: string;
      noKtp: string;
      meetingPoints?: {
        location: string;
        time: string;
      } | null;
    }[];
    picName: string;
    note?: string;
    tripType?: string;
    paymentMethod?: string;
    paymentProofUrl?: string;
    pricePerPax?: number;
    totalPrice?: number;
    additional_order?: {
      additionalId: number;
      quantity: number;
      name?: string;
      label?: string;
      price?: number;
    }[];
    invoice_url?: string | null;
    uniqueNumber?: number;
    payments?: {
      id: number;
      orderId?: string;
      status: string;
      amount: number;
      invoiceUrl?: string | null;
      createdAt?: string;
      method?: string;
      description?: string;
      agentCommisionPercentage?: number | null;
      agentCommissionPercentage?: number | null;
      items?: {
        name: string;
        price: number;
        quantity: number;
      }[];
    }[];
  };
  status: "pending" | "paid" | "expired";
  paymentScheme?: string;
  dpPaid?: boolean;
  dpForfeited?: boolean;
  createdAt: string;
  updatedAt: string;
}

