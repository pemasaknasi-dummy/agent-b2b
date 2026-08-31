import React from "react";
import ComingSoon from "../../OtherPage/ComingSoon";

export type ProductType = "flight" | "train" | "hotel";

interface BookingFlowContainerProps {
  productType: ProductType;
  title: string;
  searchFormContent?: (onSearch: () => void) => React.ReactNode;
}

export const BookingFlowContainer: React.FC<BookingFlowContainerProps> = ({
  title,
}) => {
  return <ComingSoon title={`${title} (Coming Soon)`} />;
};

export default BookingFlowContainer;
