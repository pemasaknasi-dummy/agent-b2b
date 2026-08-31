import { StatusPublish } from "../../types/common";

type CrewType = "Internal" | "Vendor";

export interface Crew {
  id: number | null;
  name: string;
  type?: {
    id: CrewType,
    label: CrewType
  };
  email?: string;
  phone?: string;
  photo?: string;
  statusPublish?: StatusPublish;
}
