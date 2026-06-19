import { Property, Booking, Notification } from '../types';

export const LOCATION_STRUCTURE = {
  USA: {
    Texas: [
      'Houston', 'Dallas', 'Austin', 'San Antonio', 'Fort Worth',
      'Plano', 'Irving', 'Frisco', 'Arlington', 'Richardson'
    ],
    Michigan: [
      'Detroit', 'Ann Arbor', 'Grand Rapids', 'Lansing', 'Warren',
      'Dearborn', 'Troy', 'Novi', 'Farmington Hills', 'Sterling Heights'
    ]
  },
  India: {
    Hyderabad: [
      'Gachibowli', 'Hitech City', 'Madhapur', 'Kondapur', 'Kukatpally',
      'Ameerpet', 'Mehdipatnam', 'Banjara Hills', 'Jubilee Hills', 'Begumpet'
    ],
    Bengaluru: [
      'Whitefield', 'Electronic City', 'Marathahalli', 'Koramangala', 'Indiranagar',
      'HSR Layout', 'Bellandur', 'JP Nagar', 'Yelahanka', 'Hebbal'
    ],
    Pune: [
      'Hinjewadi', 'Wakad', 'Baner', 'Kharadi', 'Hadapsar',
      'Viman Nagar', 'Magarpatta', 'Pimpri-Chinchwad', 'Aundh', 'Kothrud'
    ],
    Delhi: [
      'Connaught Place', 'Saket', 'Rohini', 'Dwarka', 'Karol Bagh',
      'Janakpuri', 'Lajpat Nagar', 'Vasant Kunj', 'Pitampura', 'Nehru Place'
    ],
    Mumbai: [
      'Andheri', 'Bandra', 'Powai', 'Lower Parel', 'Dadar',
      'Thane', 'Navi Mumbai', 'Goregaon', 'Malad', 'Borivali'
    ]
  }
};

export const AMENITIES_LIST = [
  'WiFi',
  'Parking',
  'Security',
  'Power Backup',
  'Reception',
  'Cafeteria',
  'Pantry',
  'Lift',
  'Air Conditioning',
  'Conference Rooms',
  'Visitor Management'
];

export const INITIAL_PROPERTIES: Property[] = [
  {
    id: 'prop-vsp-1',
    name: 'VSP Executive Hub - Hot Desk Zone',
    address: 'Near Waverock SEZ, Gachibowli',
    country: 'India',
    state: 'Hyderabad',
    city: 'Hyderabad',
    area: 'Gachibowli',
    category: 'coworking',
    subtype: 'Hot Desk',
    seatingCapacity: 45,
    price: 150, // Rs per hour
    rentalDurations: ['hourly', 'daily', 'weekly', 'monthly'],
    rating: 4.9,
    image: 'https://images.unsplash.com/photo-1497366216548-37526070297c?auto=format&fit=crop&w=800&q=80',
    images: [
      'https://images.unsplash.com/photo-1497366216548-37526070297c?auto=format&fit=crop&w=800&q=80',
      'https://images.unsplash.com/photo-1497366811353-6870744d04b2?auto=format&fit=crop&w=800&q=80',
      'https://images.unsplash.com/photo-1556761175-4b46a572b786?auto=format&fit=crop&w=800&q=80'
    ],
    description: 'Directly in Gachibowli IT Corridor, our Hot Desks give you high-speed WiFi, modern ergonomic seating, complimentary gourmet coffee, and access to premium network events. Fully managed and premium corporate setting.',
    amenities: ['WiFi', 'Air Conditioning', 'Power Backup', 'Reception', 'Pantry', 'Cafeteria'],
    isVerified: true,
    isFeatured: true,
    isPremium: true,
    ownerId: 'admin-vsp',
    ownerName: 'VSP Admin Team',
    ownerEmail: 'support@vspcowork.com',
    ownerPhone: '+91 80081 23456',
    createdAt: '2026-05-15'
  },
  {
    id: 'prop-vsp-2',
    name: 'Cyber Heights Private Cabin Suites',
    address: 'L&T Phoenix Infocity, Hitech City',
    country: 'India',
    state: 'Hyderabad',
    city: 'Hyderabad',
    area: 'Hitech City',
    category: 'coworking',
    subtype: 'Private Cabin',
    seatingCapacity: 8,
    price: 3200, // Rs per day
    rentalDurations: ['daily', 'weekly', 'monthly'],
    rating: 4.8,
    image: 'https://images.unsplash.com/photo-1431540015161-0bf868a2d407?auto=format&fit=crop&w=800&q=80',
    images: [
      'https://images.unsplash.com/photo-1431540015161-0bf868a2d407?auto=format&fit=crop&w=800&q=80',
      'https://images.unsplash.com/photo-1517502884422-41eaaced0168?auto=format&fit=crop&w=800&q=80'
    ],
    description: 'Fully insulated premium dynamic cabins for startups and corporate executives. Soundproof structure, local file servers, electronic badge access, 24/7 HVAC, and dedicated pantry.',
    amenities: ['WiFi', 'Air Conditioning', 'Security', 'Reception', 'Pantry', 'Power Backup', 'Conference Rooms', 'Visitor Management'],
    isVerified: true,
    isFeatured: false,
    isPremium: true,
    ownerId: 'admin-vsp',
    ownerName: 'VSP Admin Team',
    ownerEmail: 'support@vspcowork.com',
    ownerPhone: '+91 80081 23456',
    createdAt: '2026-06-01'
  },
  {
    id: 'prop-vsp-3',
    name: 'VSP Luxury Residence Villa',
    address: 'Road No. 10, Jubilee Hills',
    country: 'India',
    state: 'Hyderabad',
    city: 'Hyderabad',
    area: 'Jubilee Hills',
    category: 'buy_residential',
    subtype: 'Villa',
    price: 85000000, // ₹8.5 Crore
    rating: 5.0,
    image: 'https://images.unsplash.com/photo-1613977257363-707ba9348227?auto=format&fit=crop&w=800&q=80',
    images: [
      'https://images.unsplash.com/photo-1613977257363-707ba9348227?auto=format&fit=crop&w=800&q=80',
      'https://images.unsplash.com/photo-1512917774080-9991f1c4c750?auto=format&fit=crop&w=800&q=80'
    ],
    description: 'An executive standard 5-BHK luxury estate villa nestled in the elite neighborhood of Jubilee Hills. Crafted with top-tier Italian marbles, smart automated home features, security guards cabin, independent power plant backup and massive multi-vehicle parking.',
    amenities: ['Parking', 'Security', 'Power Backup', 'Air Conditioning'],
    isVerified: true,
    isFeatured: true,
    isPremium: true,
    ownerId: 'user-prakash',
    ownerName: 'Prakash Raj',
    ownerEmail: 'prakash@gmail.com',
    ownerPhone: '+91 99001 22334',
    createdAt: '2026-06-10'
  },
  {
    id: 'prop-vsp-4',
    name: 'Modern 3BHK Premium Apartment',
    address: 'Varthur Main Road, Whitefield',
    country: 'India',
    state: 'Bengaluru',
    city: 'Bengaluru',
    area: 'Whitefield',
    category: 'buy_residential',
    subtype: 'Apartment',
    price: 16500000, // ₹1.65 Crore
    rating: 4.6,
    image: 'https://images.unsplash.com/photo-1545324418-cc1a3fa10c00?auto=format&fit=crop&w=800&q=80',
    images: [
      'https://images.unsplash.com/photo-1545324418-cc1a3fa10c00?auto=format&fit=crop&w=800&q=80',
      'https://images.unsplash.com/photo-1512918728675-ed5a9ecdebfd?auto=format&fit=crop&w=800&q=80'
    ],
    description: 'A spacious and highly ventilated apartment in Whitefield tech zone. Centered between main high schools and corporate tech parks. Fully loaded smart amenities, continuous dual power supply, and covered double parking.',
    amenities: ['Parking', 'Security', 'Power Backup', 'Lift', 'Air Conditioning'],
    isVerified: false, // Pending Approval state
    isFeatured: false,
    isPremium: false,
    ownerId: 'user-amit',
    ownerName: 'Amit Sharma',
    ownerEmail: 'amit.sharma@outlook.com',
    ownerPhone: '+91 98882 11223',
    createdAt: '2026-06-14'
  },
  {
    id: 'prop-vsp-5',
    name: 'Prestige Tech Center Corporate Office Space',
    address: 'Outer Ring Road, Bellandur',
    country: 'India',
    state: 'Bengaluru',
    city: 'Bengaluru',
    area: 'Bellandur',
    category: 'rent_commercial',
    subtype: 'Office Spaces',
    price: 450000, // ₹4.5 Lakh / month
    rentalDurations: ['monthly'],
    rating: 4.7,
    image: 'https://images.unsplash.com/photo-1497215842964-222b430eb094?auto=format&fit=crop&w=800&q=80',
    images: [
      'https://images.unsplash.com/photo-1497215842964-222b430eb094?auto=format&fit=crop&w=800&q=80',
      'https://images.unsplash.com/photo-1486406146926-c627a92ad1ab?auto=format&fit=crop&w=800&q=80'
    ],
    description: 'World-class Grade-A corporate office space. Perfect for technology back-offices or multi-national headquarters. Fully furnished with 80 work stations, 3 manager cabins, a reception desk, and visitor management facility.',
    amenities: ['WiFi', 'Parking', 'Security', 'Power Backup', 'Reception', 'Cafeteria', 'Pantry', 'Lift', 'Air Conditioning', 'Conference Rooms', 'Visitor Management'],
    isVerified: true,
    isFeatured: true,
    isPremium: true,
    ownerId: 'admin-vsp',
    ownerName: 'VSP Corporate Realty',
    ownerEmail: 'leasing@vspcowork.com',
    ownerPhone: '+91 80081 23456',
    createdAt: '2026-05-20'
  },
  {
    id: 'prop-vsp-6',
    name: 'Texas Tech Towers - Modern HQ Block',
    address: '600 Congress Ave, Austin',
    country: 'USA',
    state: 'Texas',
    city: 'Austin',
    area: 'Downtown Austin',
    category: 'buy_commercial',
    subtype: 'Commercial Building',
    price: 14500000, // $14.5 Million
    rating: 4.9,
    image: 'https://images.unsplash.com/photo-1554469384-e58fac16e23a?auto=format&fit=crop&w=800&q=80',
    images: [
      'https://images.unsplash.com/photo-1554469384-e58fac16e23a?auto=format&fit=crop&w=800&q=80',
      'https://images.unsplash.com/photo-1486406146926-c627a92ad1ab?auto=format&fit=crop&w=800&q=80'
    ],
    description: 'Iconic multistory corporate asset in the thriving tech and innovation center of Austin, Texas. Certified carbon-neutral building with high-capacity loading docks, massive visitor entrance courtyard, and premium security operations.',
    amenities: ['Parking', 'Security', 'Power Backup', 'Reception', 'Lift', 'Air Conditioning', 'Visitor Management'],
    isVerified: true,
    isFeatured: true,
    isPremium: true,
    ownerId: 'user-john',
    ownerName: 'John Miller',
    ownerEmail: 'john.miller@millergroup.com',
    ownerPhone: '+1 (512) 555-0199',
    createdAt: '2026-04-10'
  },
  {
    id: 'prop-vsp-7',
    name: 'Ann Arbor High-Density Premium Warehouse',
    address: 'Enterprise Way, Ann Arbor',
    country: 'USA',
    state: 'Michigan',
    city: 'Ann Arbor',
    area: 'Research Parkway',
    category: 'buy_commercial',
    subtype: 'Warehouse',
    price: 4800000, // $4.8 Million
    rating: 4.5,
    image: 'https://images.unsplash.com/photo-1586528116311-ad8dd3c8310d?auto=format&fit=crop&w=800&q=80',
    images: [
      'https://images.unsplash.com/photo-1586528116311-ad8dd3c8310d?auto=format&fit=crop&w=800&q=80'
    ],
    description: 'Advanced logistical distribution and warehousing center equipped with high-efficiency temperature controls, heavy-load floor structure, gated trailer layout, and continuous security oversight.',
    amenities: ['Parking', 'Security', 'Power Backup', 'Air Conditioning'],
    isVerified: true,
    isFeatured: false,
    isPremium: false,
    ownerId: 'user-john',
    ownerName: 'John Miller',
    ownerEmail: 'john.miller@millergroup.com',
    ownerPhone: '+1 (512) 555-0199',
    createdAt: '2026-05-18'
  },
  {
    id: 'prop-vsp-8',
    name: 'VSP Executive Conference Room',
    address: 'Bandra Kurla Complex, Bandra',
    country: 'India',
    state: 'Mumbai',
    city: 'Mumbai',
    area: 'Bandra',
    category: 'coworking',
    subtype: 'Conference Room',
    seatingCapacity: 14,
    price: 800, // Rs per hour
    rentalDurations: ['hourly', 'daily'],
    rating: 4.8,
    image: 'https://images.unsplash.com/photo-1517245386807-bb43f82c33c4?auto=format&fit=crop&w=800&q=80',
    images: [
      'https://images.unsplash.com/photo-1517245386807-bb43f82c33c4?auto=format&fit=crop&w=800&q=80'
    ],
    description: 'Stunning professional boardroom featuring interactive smartboard technology, ultra-fast fibre-optic network feeds, sound insulated glass bounds, and live catering coordination options upon request.',
    amenities: ['WiFi', 'Air Conditioning', 'Power Backup', 'Reception', 'Conference Rooms', 'Visitor Management', 'Pantry'],
    isVerified: true,
    isFeatured: true,
    isPremium: false,
    ownerId: 'admin-vsp',
    ownerName: 'VSP Admin Team',
    ownerEmail: 'support@vspcowork.com',
    ownerPhone: '+91 80081 23456',
    createdAt: '2026-06-11'
  }
];

export const INITIAL_BOOKINGS: Booking[] = [
  {
    id: 'VSP-BOOK-101',
    propertyId: 'prop-vsp-1',
    propertyName: 'VSP Executive Hub - Hot Desk Zone',
    propertyImage: 'https://images.unsplash.com/photo-1497366216548-37526070297c?auto=format&fit=crop&w=400&q=80',
    propertyAddress: 'Near Waverock SEZ, Gachibowli, Hyderabad',
    userId: 'user-standard',
    userName: 'Shaik Shareef',
    userPhone: '+91 99887 76655',
    userEmail: 'shaikshareef2845@gmail.com',
    date: '2026-06-20',
    timeSlot: '09:00 AM - 12:00 PM',
    duration: 'hourly',
    quantity: 1,
    subtotal: 450,
    taxes: 81,
    totalAmount: 531,
    status: 'accepted',
    paymentMethod: 'UPI',
    paymentStatus: 'paid',
    bookingDate: '2026-06-15 11:30 AM',
    qrCodeValue: 'VSPCOSPACE-101-SECURE'
  },
  {
    id: 'VSP-BOOK-102',
    propertyId: 'prop-vsp-2',
    propertyName: 'Cyber Heights Private Cabin Suites',
    propertyImage: 'https://images.unsplash.com/photo-1431540015161-0bf868a2d407?auto=format&fit=crop&w=400&q=80',
    propertyAddress: 'L&T Phoenix Infocity, Hitech City, Hyderabad',
    userId: 'user-standard',
    userName: 'Shaik Shareef',
    userPhone: '+91 99887 76655',
    userEmail: 'shaikshareef2845@gmail.com',
    date: '2026-06-22',
    timeSlot: 'Full Day',
    duration: 'daily',
    quantity: 1,
    subtotal: 3200,
    taxes: 576,
    totalAmount: 3776,
    status: 'pending',
    paymentMethod: 'Credit Card',
    paymentStatus: 'paid',
    bookingDate: '2026-06-16 09:12 AM',
    qrCodeValue: 'VSPCOSPACE-102-SECURE'
  }
];

export const INITIAL_NOTIFICATIONS: Notification[] = [
  {
    id: 'notif-1',
    title: 'Welcome to VSP Coworking Space!',
    message: 'Explore premium residential real estate, commercial buildings, and instantly bookable coworking hot desks, cabins, and suites across India and USA.',
    type: 'promo',
    createdAt: '2026-06-16 08:30 AM',
    read: false
  },
  {
    id: 'notif-2',
    title: 'Booking Confirmed - Shaik Shareef',
    message: 'Your hot desk booking VSP-BOOK-101 for Waverock SEZ, Gachibowli has been confirmed.',
    type: 'booking_confirmed',
    createdAt: '2026-06-15 11:30 AM',
    read: true
  }
];
