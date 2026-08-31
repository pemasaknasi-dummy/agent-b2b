export const revenueData = [
  { period: 'Jan', xenditAndroid: 125000000, xenditIos: 85000000, cmsAgent: 45000000, cmsAdmin: 32000000, cmsMarketplace: 28000000 },
  { period: 'Feb', xenditAndroid: 142000000, xenditIos: 92000000, cmsAgent: 52000000, cmsAdmin: 38000000, cmsMarketplace: 31000000 },
  { period: 'Mar', xenditAndroid: 158000000, xenditIos: 98000000, cmsAgent: 48000000, cmsAdmin: 42000000, cmsMarketplace: 35000000 },
  { period: 'Apr', xenditAndroid: 178000000, xenditIos: 112000000, cmsAgent: 55000000, cmsAdmin: 45000000, cmsMarketplace: 38000000 },
  { period: 'May', xenditAndroid: 195000000, xenditIos: 125000000, cmsAgent: 62000000, cmsAdmin: 48000000, cmsMarketplace: 42000000 },
  { period: 'Jun', xenditAndroid: 215000000, xenditIos: 138000000, cmsAgent: 68000000, cmsAdmin: 52000000, cmsMarketplace: 45000000 },
];

export const destinationData = [
  { name: 'Bali', trips: 1245 },
  { name: 'Lombok', trips: 892 },
  { name: 'Raja Ampat', trips: 756 },
  { name: 'Yogyakarta', trips: 634 },
  { name: 'Labuan Bajo', trips: 589 },
  { name: 'Bromo', trips: 478 },
  { name: 'Bandung', trips: 412 },
  { name: 'Malang', trips: 356 },
  { name: 'Wakatobi', trips: 298 },
  { name: 'Belitung', trips: 245 },
];

export const tripStatusData = [
  { period: 'Jan', departed: 450, cancelled: 35, refund: 22, reschedule: 18, destinationChange: 8 },
  { period: 'Feb', departed: 520, cancelled: 42, refund: 28, reschedule: 22, destinationChange: 12 },
  { period: 'Mar', departed: 580, cancelled: 38, refund: 25, reschedule: 20, destinationChange: 10 },
  { period: 'Apr', departed: 620, cancelled: 45, refund: 32, reschedule: 25, destinationChange: 14 },
  { period: 'May', departed: 680, cancelled: 52, refund: 35, reschedule: 28, destinationChange: 16 },
  { period: 'Jun', departed: 750, cancelled: 48, refund: 30, reschedule: 24, destinationChange: 12 },
];

export const cancelReasonData = [
  { reason: 'Weather Conditions', count: 85, percentage: 32.8 },
  { reason: 'Personal Emergency', count: 62, percentage: 23.9 },
  { reason: 'Insufficient Participants', count: 48, percentage: 18.5 },
  { reason: 'Health Issues', count: 38, percentage: 14.7 },
  { reason: 'Schedule Conflict', count: 26, percentage: 10.1 },
];

export const promoData = [
  { id: '1', name: 'Early Bird Summer', startDate: new Date(2024, 5, 1), endDate: new Date(2024, 6, 31), status: 'active', discount: '25%' },
  { id: '2', name: 'Weekend Getaway', startDate: new Date(2024, 6, 15), endDate: new Date(2024, 7, 15), status: 'upcoming', discount: '15%' },
  { id: '3', name: 'Flash Sale Raja Ampat', startDate: new Date(2024, 7, 1), endDate: new Date(2024, 7, 7), status: 'upcoming', discount: '30%' },
  { id: '4', name: 'Spring Festival', startDate: new Date(2024, 2, 1), endDate: new Date(2024, 3, 30), status: 'expired', discount: '20%' },
  { id: '5', name: 'New Year Special', startDate: new Date(2024, 0, 1), endDate: new Date(2024, 0, 31), status: 'expired', discount: '35%' },
  { id: '6', name: 'Independence Day', startDate: new Date(2024, 7, 10), endDate: new Date(2024, 7, 20), status: 'upcoming', discount: '17%' },
];

export const kpiData = {
  totalRevenue: { label: 'Total Revenue', value: 2485000000, change: 12.5, changeType: 'increase' as const },
  totalTrips: { label: 'Total Trips', value: 3600, change: 8.3, changeType: 'increase' as const },
  activeUsers: { label: 'Active Users', value: 24580, change: 15.2, changeType: 'increase' as const },
  avgBookingValue: { label: 'Avg Booking Value', value: 2850000, change: -2.1, changeType: 'decrease' as const },
  cmsItems: { label: 'CMS Items', value: 1248, change: 5.6, changeType: 'increase' as const },
  totalVendors: { label: 'Total Vendors', value: 186, change: 12.0, changeType: 'increase' as const },
};

export const cmsItemsGrowth = [
  { period: 'Jan', items: 980 },
  { period: 'Feb', items: 1020 },
  { period: 'Mar', items: 1065 },
  { period: 'Apr', items: 1120 },
  { period: 'May', items: 1185 },
  { period: 'Jun', items: 1248 },
];

export const vendorGrowth = [
  { period: 'Jan', vendors: 145 },
  { period: 'Feb', vendors: 152 },
  { period: 'Mar', vendors: 160 },
  { period: 'Apr', vendors: 168 },
  { period: 'May', vendors: 178 },
  { period: 'Jun', vendors: 186 },
];