import { GridIcon } from "../icons";
import {
  User,
  LucideShieldUser,
  ClipboardPenLine,
} from "lucide-react";

export type NavItem = {
  name: string;
  icon: React.ReactNode;
  path?: string;
  slug?: string;
  subItems?: { name: string; icon?: React.ReactNode; path: string; pro?: boolean; new?: boolean; slug?: string }[];
  requiredPermission?: string;
};

export const navItems: NavItem[] = [
  {
    icon: <GridIcon />,
    name: "Dashboard",
    path: "/",
    slug: "dashboard",
  },
  {
    icon: <ClipboardPenLine />,
    name: "Booking",
    path: "/booking",
    slug: "booking",
  },
];

export const otherItems: NavItem[] = [
 
];
