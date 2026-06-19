export type PropertyCategory = 'buy_residential' | 'buy_commercial' | 'rent_commercial' | 'coworking';

export type PropertySubtype =
  // Residential Buy
  | 'Apartment' | 'Villa' | 'Independent House' | 'Plot'
  // Commercial Buy
  | 'Office Space' | 'Commercial Building' | 'Retail Shop' | 'Warehouse' | 'Business Center' | 'Commercial Plot'
  // Rent Commercial
  | 'Office Spaces' | 'Coworking Spaces' | 'Meeting Rooms' | 'Conference Rooms' | 'Commercial Buildings' | 'Retail Spaces' | 'Warehouses' | 'Business Centers'
  // Coworking Space Booking
  | 'Hot Desk' | 'Dedicated Desk' | 'Private Cabin' | 'Meeting Room' | 'Conference Room' | 'Event Space';

export type RentalDuration = 'hourly' | 'daily' | 'weekly' | 'monthly';

export interface Property {
  id: string;
  name: string;
  address: string;
  country: 'USA' | 'India';
  state: string; // Texas, Michigan, Telangana (Hyderabad), Karnataka (Bengaluru), Maharashtra (Pune, Mumbai), Delhi (Delhi)
  city: string; // Houston, Dallas, Gachibowli, etc.
  area: string; // Specific neighborhood or sub-locality
  category: PropertyCategory;
  subtype: PropertySubtype;
  seatingCapacity?: number; // seating capacity if applicable
  price: number; // base price (could be buy total or rent per cycle)
  rentalDurations?: RentalDuration[]; // e.g. ['hourly', 'daily'] for Coworking or Rent Commercial
  rating: number;
  image: string;
  images: string[];
  description: string;
  amenities: string[];
  isVerified: boolean; // Managed by Super Admin
  isFeatured?: boolean;
  isPremium?: boolean;
  ownerName: string;
  ownerEmail: string;
  ownerPhone: string;
  ownerId: string;
  createdAt: string;
  documentUrl?: string;
  videoUrl?: string;
  reviewsCount?: number;
}

export type BookingStatus = 'pending' | 'accepted' | 'rejected' | 'cancelled';

export interface Booking {
  id: string;
  propertyId: string;
  propertyName: string;
  propertyImage: string;
  propertyAddress: string;
  userId: string;
  userName: string;
  userPhone: string;
  userEmail: string;
  date: string; // e.g. "2026-06-18"
  timeSlot: string; // e.g. "09:00 AM - 10:00 AM" or "Full Day"
  duration: RentalDuration | 'one_time_buy'; // rental duration or buy purchase
  quantity: number; // e.g. seats or files
  subtotal: number;
  taxes: number;
  totalAmount: number;
  status: BookingStatus;
  paymentMethod: 'UPI' | 'Credit Card' | 'Debit Card' | 'Net Banking';
  paymentStatus: 'paid' | 'pending' | 'refunded';
  bookingDate: string;
  qrCodeValue: string;
}

export interface UserProfile {
  id: string;
  firstName: string;
  lastName: string;
  name: string;
  email: string;
  phone: string;
  role: 'Super Admin' | 'User';
  company?: string;
  avatar?: string;
  country: string;
  city: string;
  createdAt: string;
  subscriptionPlan?: 'Free' | 'Executive Pass' | 'Corporate VIP';
  subscriptionExpires?: string;
}

export interface Inquiry {
  id: string;
  propertyId: string;
  propertyName: string;
  propertyCategory: PropertyCategory;
  userId: string;
  userName: string;
  userEmail: string;
  userPhone: string;
  message: string;
  category: 'site_visit' | 'pricing' | 'negotiation' | 'general';
  preferredDate?: string;
  status: 'pending' | 'contacted' | 'resolved';
  createdAt: string;
}

export interface Notification {
  id: string;
  title: string;
  message: string;
  type: 'booking_confirmed' | 'booking_cancelled' | 'property_approved' | 'property_rejected' | 'new_inquiry' | 'price_drop' | 'promo';
  createdAt: string;
  read: boolean;
}
