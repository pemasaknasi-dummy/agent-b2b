import { API_URL } from "../../constants/constants";
import { getSession } from "../../utils/session";

// ─── Helper ─────────────────────────────────────────────────────────────────

function authHeaders() {
  const session = getSession();
  const token = session?.token || session;
  return {
    "Content-Type": "application/json",
    Authorization: `Bearer ${token}`,
  } as Record<string, string>;
}

async function handleResponse<T = any>(res: Response): Promise<T> {
  const json = await res.json();
  if (!res.ok) {
    throw new Error(json.error || "Request gagal");
  }
  return json as T;
}

// ─── Types ──────────────────────────────────────────────────────────────────

export interface AdditionalOrderItem {
  additionalId: number;
  quantity: number;
}

export interface ParticipantPayload {
  name: string;
  email?: string;
  noKtp: string;
  phone: string;
  gender?: string;
  dateOfBirth?: string;
  meetingPointId?: string;
}

export interface UpdateParticipantPayload {
  participantId: number;
  name: string;
  phone: string;
  email?: string;
  noKtp?: string;
  gender?: string;
  dateOfBirth?: string;
  meetingPointId?: string;
  oldNoKtp?: string;
  oldName?: string;
  oldEmail?: string;
}

// ─── API Functions ──────────────────────────────────────────────────────────

/**
 * Fetch booking detail for agent
 */
export async function fetchAgentBookingDetail(bookingId: string) {
  const res = await fetch(`${API_URL}/agent/booking/${bookingId}`, {
    headers: authHeaders(),
  });
  return handleResponse(res);
}

/**
 * Fetch trip data by ID (public, no auth required)
 */
export async function fetchTripData(tripId: number) {
  const res = await fetch(`${API_URL}/trips/${tripId}?source=cms`);
  return res.json();
}

/**
 * Fetch participant audit logs
 */
export async function fetchParticipantLogs(bookingId: string) {
  const res = await fetch(`${API_URL}/bookings/${bookingId}/participant-logs`, {
    headers: authHeaders(),
  });
  if (!res.ok) return { items: [] };
  return res.json();
}

/**
 * Generate repayment invoice (pelunasan DP)
 */
export async function createRepaymentInvoice(
  bookingId: number,
  paymentMethod: string
): Promise<{ invoiceUrl?: string }> {
  const res = await fetch(`${API_URL}/bookings/repayment/${bookingId}`, {
    method: "POST",
    headers: authHeaders(),
    body: JSON.stringify({ paymentMethod: paymentMethod.toLowerCase() }),
  });
  return handleResponse(res);
}

/**
 * Fetch add-participant price summary
 */
export async function fetchAddParticipantsSummary(
  bookingId: number,
  slots: number,
  additionalOrder: AdditionalOrderItem[]
) {
  const res = await fetch(`${API_URL}/bookings/${bookingId}/add-participants-summary`, {
    method: "POST",
    headers: authHeaders(),
    body: JSON.stringify({
      slots,
      additional_order: additionalOrder,
    }),
  });
  if (!res.ok) return null;
  return res.json();
}

/**
 * Add participants to a booking (with Xendit payment)
 */
export async function addParticipants(
  bookingId: number,
  participants: ParticipantPayload[],
  paymentMethod: string,
  additionalOrder: AdditionalOrderItem[],
  slots?: number
): Promise<{ invoiceUrl?: string }> {
  const res = await fetch(`${API_URL}/bookings/${bookingId}/add-participants`, {
    method: "POST",
    headers: authHeaders(),
    body: JSON.stringify({
      participants,
      slots,
      paymentMethod,
      additional_order: additionalOrder,
    }),
  });
  return handleResponse(res);
}

/**
 * Update participant data
 */
export async function updateParticipants(
  bookingId: number,
  participants: UpdateParticipantPayload[]
): Promise<any> {
  const res = await fetch(`${API_URL}/bookings/${bookingId}/update-participant`, {
    method: "PUT",
    headers: authHeaders(),
    body: JSON.stringify({ participants }),
  });
  return handleResponse(res);
}

/**
 * Order additional services via Xendit
 */
export async function orderAdditional(
  bookingId: number,
  paymentMethod: string,
  additionalOrder: AdditionalOrderItem[]
): Promise<{ invoiceUrl?: string }> {
  const res = await fetch(`${API_URL}/bookings/${bookingId}/order-additional`, {
    method: "POST",
    headers: authHeaders(),
    body: JSON.stringify({
      paymentMethod,
      additional_order: additionalOrder,
    }),
  });
  return handleResponse(res);
}
