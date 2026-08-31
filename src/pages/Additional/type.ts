import type { StatusPublish } from "../../types/common"

export interface AdditionalOrders {
  quantity: number
  additionalId: number
}

export interface AdditionalPrices {
  price: number;
  basePrice: number;
  promoPrice: number;
  additionalId: number;
}

export interface Additional {
    id: number
    name: string
    unit: string
    statusPublish: StatusPublish
}