import { StatusPublish } from "../../types/common";

export interface Term {
  id: number;
  title: string;
  content: string;
  statusPublish: StatusPublish;
  version?: string;
  createdAt?: Date | string;
  updatedAt?: Date | string;
}
