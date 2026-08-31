import { createContext, useContext, useState, ReactNode } from 'react';

type TripType = 'open' | 'private';

interface DashboardFilterContextType {
  tripType: TripType;
  setTripType: (type: string) => void;
}

const DashboardFilterContext = createContext<DashboardFilterContextType | undefined>(undefined);

export function DashboardFilterProvider({ children }: { children: ReactNode }) {
  const [tripType, setTripType] = useState<TripType>('open');

  const handleSetTripType = (type: string) => {
    setTripType(type as TripType);
  };

  return (
    <DashboardFilterContext.Provider value={{ tripType, setTripType: handleSetTripType }}>
      {children}
    </DashboardFilterContext.Provider>
  );
}

export function useDashboardFilter() {
  const context = useContext(DashboardFilterContext);
  if (context === undefined) {
    throw new Error('useDashboardFilter must be used within a DashboardFilterProvider');
  }
  return context;
}
