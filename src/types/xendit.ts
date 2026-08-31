export interface XenditRawResponse {
  id: string;
  items: XenditItem[];
  amount: number;
  status: string;
  userId: string;
  created: string;
  updated: string;
  webhook: XenditWebhook;
  currency: string;
  expiryDate: string;
  externalId: string;
  invoiceUrl: string;
  payerEmail: string;
  description: string;
  merchantName: string;
  availableBanks: XenditBank[];
  shouldSendEmail: boolean;
  availableQrCodes: any[];
  availableEwallets: any[];
  availablePaylaters: any[];
  failureRedirectUrl: string;
  successRedirectUrl: string;
  availableDirectDebits: any[];
  availableRetailOutlets: any[];
  shouldExcludeCreditCard: boolean;
  merchantProfilePictureUrl: string;
  customerNotificationPreference: {
    invoicePaid: string[];
    invoiceCreated: string[];
    invoiceReminder: string[];
  };
}

export interface XenditItem {
  name: string;
  price: number;
  quantity: number;
}

export interface XenditWebhook {
  id: string;
  items: XenditItem[];
  amount: number;
  status: string;
  created: string;
  is_high: boolean;
  paid_at: string;
  updated: string;
  user_id: string;
  currency: string;
  bank_code: string;
  payment_id: string;
  description: string;
  external_id: string;
  paid_amount: number;
  payer_email: string;
  merchant_name: string;
  payment_method: string;
  payment_channel: string;
  payment_destination: string;
  failure_redirect_url: string;
  success_redirect_url: string;
}

export interface XenditBank {
  bankCode: string;
  bankBranch: string;
  collectionType: string;
  transferAmount: number;
  accountHolderName: string;
}