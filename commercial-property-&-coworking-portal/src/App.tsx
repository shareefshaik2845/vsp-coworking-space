import React, { useState, useTransition } from 'react';
import { Property, Booking, UserProfile, PropertyCategory, RentalDuration, BookingStatus, Inquiry } from './types';
import { INITIAL_PROPERTIES, INITIAL_BOOKINGS } from './data/mockData';

// Components
import AuthFlow from './components/AuthFlow';
import RoleSwitcher from './components/RoleSwitcher';
import PropertySearchFilters from './components/PropertySearchFilters';
import PropertyCard from './components/PropertyCard';
import PropertyDetailsView from './components/PropertyDetailsView';
import BookingSummaryModal from './components/BookingSummaryModal';
import BookingConfirmationScreen from './components/BookingConfirmationScreen';
import UserDashboard from './components/UserDashboard';
import AdminDashboard from './components/AdminDashboard';
import ComparisonModal from './components/ComparisonModal';

// Lucide icons
import { Building2, Search, CalendarDays, ShieldCheck, Heart, LayoutDashboard, Layers, LogOut } from 'lucide-react';

export default function App() {
  const [isPending, startTransition] = useTransition();

  // 1. Authentication Status
  const [isAuthenticated, setIsAuthenticated] = useState<boolean>(false);
  const [activeProfile, setActiveProfile] = useState<UserProfile | null>(null);

  // 2. Core Entities Store
  const [properties, setProperties] = useState<Property[]>(INITIAL_PROPERTIES);
  const [bookings, setBookings] = useState<Booking[]>(INITIAL_BOOKINGS);
  const [inquiries, setInquiries] = useState<Inquiry[]>([
    {
      id: 'inq-vsp-1',
      propertyId: 'prop-vsp-3',
      propertyName: 'VSP Luxury Residence Villa',
      propertyCategory: 'buy_residential',
      userId: 'user-standard',
      userName: 'Shaik Shareef',
      userEmail: 'shaikshareef2845@gmail.com',
      userPhone: '+91 99887 76655',
      message: 'Interested in structural layout. Would love to schedule a physical inspection this Sunday.',
      category: 'site_visit',
      preferredDate: '2026-06-21',
      status: 'pending',
      createdAt: '2026-06-16'
    }
  ]);
  const [favorites, setFavorites] = useState<string[]>(['prop-vsp-1', 'prop-vsp-3']);
  const [comparedProperties, setComparedProperties] = useState<Property[]>([]);

  // 3. UI State Managers (User view: 'catalog' | 'dashboard')
  const [userActiveView, setUserActiveView] = useState<'catalog' | 'dashboard'>('catalog');
  const [showComparisonBox, setShowComparisonBox] = useState<boolean>(false);

  // Advanced Search parameters
  const [searchQuery, setSearchQuery] = useState('');
  const [selectedCategory, setSelectedCategory] = useState<PropertyCategory | 'all'>('coworking');
  const [selectedSubtype, setSelectedSubtype] = useState<string>('all');
  
  // Location hierarchy
  const [selectedCountry, setSelectedCountry] = useState<'All' | 'USA' | 'India'>('All');
  const [selectedState, setSelectedState] = useState('All States');
  const [selectedCity, setSelectedCity] = useState('All Cities');
  const [selectedArea, setSelectedArea] = useState('All Areas');

  const [capacityFilter, setCapacityFilter] = useState<number>(0);
  const [budgetMax, setBudgetMax] = useState<number>(100000000); // Massive cap default
  const [selectedAmenities, setSelectedAmenities] = useState<string[]>([]);
  const [filterVerifiedOnly, setFilterVerifiedOnly] = useState(false);
  const [filterFeaturedOnly, setFilterFeaturedOnly] = useState(false);
  const [filterPremiumOnly, setFilterPremiumOnly] = useState(false);
  const [showAdvanced, setShowAdvanced] = useState(false);

  // 4. Booking checkout pipeline states
  const [focusedProperty, setFocusedProperty] = useState<Property | null>(null);
  const [activeCheckoutConfig, setActiveCheckoutConfig] = useState<{
    duration: RentalDuration;
    date: string;
    timeSlot: string;
    subtotal: number;
    taxes: number;
    totalAmount: number;
  } | null>(null);
  const [confirmedBooking, setConfirmedBooking] = useState<Booking | null>(null);

  // 5. Authentication completion hook
  const handleAuthComplete = (profile: UserProfile) => {
    setActiveProfile(profile);
    setIsAuthenticated(true);
  };

  // 6. Role Switch handler (for fast review swapping)
  const handleRoleChange = (role: 'Super Admin' | 'User') => {
    if (!activeProfile) return;
    startTransition(() => {
      const updated = { ...activeProfile, role };
      setActiveProfile(updated);
      
      // Close active modals and overlay pipelines
      setFocusedProperty(null);
      setActiveCheckoutConfig(null);
      setConfirmedBooking(null);
    });
  };

  // 7. Favorite toggle helper
  const handleToggleFavorite = (propId: string) => {
    setFavorites(prev => 
      prev.includes(propId) ? prev.filter(id => id !== propId) : [...prev, propId]
    );
  };

  // 8. Comparison selection helper
  const handleToggleComparison = (prop: Property) => {
    setComparedProperties(prev => {
      const exists = prev.some(p => p.id === prop.id);
      if (exists) {
        return prev.filter(p => p.id !== prop.id);
      } else {
        if (prev.length >= 3) {
          alert('You can compare a maximum of 3 properties side-by-side.');
          return prev;
        }
        return [...prev, prop];
      }
    });
  };

  // 9. Location specific properties matching filters
  const getFilteredProperties = () => {
    return properties.filter((prop) => {
      // Keyword Text match
      if (searchQuery) {
        const query = searchQuery.toLowerCase();
        const matchesName = prop.name.toLowerCase().includes(query);
        const matchesAddr = prop.address.toLowerCase().includes(query);
        const matchesDesc = prop.description?.toLowerCase().includes(query) ?? false;
        const matchesLoc = prop.city.toLowerCase().includes(query) || (prop.area?.toLowerCase().includes(query) ?? false);
        if (!matchesName && !matchesAddr && !matchesDesc && !matchesLoc) return false;
      }

      // Country index match
      if (selectedCountry !== 'All' && prop.country !== selectedCountry) return false;

      // State index match
      if (selectedState !== 'All States' && prop.state !== selectedState) return false;

      // USA City match
      if (selectedCountry === 'USA' && selectedCity !== 'All Cities' && prop.city !== selectedCity) return false;

      // India Area match
      if (selectedCountry === 'India' && selectedArea !== 'All Areas' && prop.area !== selectedArea) return false;

      // Offer Type category match
      if (selectedCategory !== 'all' && prop.category !== selectedCategory) return false;

      // Variant Subtype match
      if (selectedSubtype !== 'all' && prop.subtype !== selectedSubtype) return false;

      // Capacity bucket check
      if (capacityFilter > 0 && prop.seatingCapacity) {
        if (capacityFilter === 1 && (prop.seatingCapacity < 1 || prop.seatingCapacity > 10)) return false;
        if (capacityFilter === 10 && (prop.seatingCapacity < 10 || prop.seatingCapacity > 50)) return false;
        if (capacityFilter === 50 && (prop.seatingCapacity < 50 || prop.seatingCapacity > 150)) return false;
        if (capacityFilter === 150 && prop.seatingCapacity <= 150) return false;
      }

      // Pricing check
      if (prop.price > budgetMax) return false;

      // Verification checks for general users
      if (activeProfile?.role === 'User' && !prop.isVerified && prop.ownerId !== activeProfile?.id) {
        return false;
      }

      // Custom standards badges
      if (filterVerifiedOnly && !prop.isVerified) return false;
      if (filterFeaturedOnly && !prop.isFeatured) return false;
      if (filterPremiumOnly && !prop.isPremium) return false;

      // Selected facilities checks
      if (selectedAmenities.length > 0) {
        const hasAllSelected = selectedAmenities.every(am => prop.amenities.includes(am));
        if (!hasAllSelected) return false;
      }

      return true;
    });
  };

  const filteredProperties = getFilteredProperties();

  const handleToggleAmenity = (amenity: string) => {
    setSelectedAmenities(prev =>
      prev.includes(amenity) ? prev.filter((a) => a !== amenity) : [...prev, amenity]
    );
  };

  // 10. Booking callbacks
  const handleInitiateBooking = (config: typeof activeCheckoutConfig) => {
    setActiveCheckoutConfig(config);
  };

  const handlePaymentSuccess = (method: 'UPI' | 'Credit Card' | 'Debit Card' | 'Net Banking') => {
    if (!focusedProperty || !activeCheckoutConfig || !activeProfile) return;

    const netAmount = activeCheckoutConfig.totalAmount;
    const generated: Booking = {
      id: `VSP-BOOK-${Math.floor(10000 + Math.random() * 90000)}`,
      propertyId: focusedProperty.id,
      propertyName: focusedProperty.name,
      propertyImage: focusedProperty.image,
      propertyAddress: focusedProperty.address,
      userId: activeProfile.id,
      userName: activeProfile.name,
      userPhone: activeProfile.phone,
      userEmail: activeProfile.email,
      date: activeCheckoutConfig.date,
      timeSlot: activeCheckoutConfig.timeSlot,
      duration: activeCheckoutConfig.duration,
      quantity: 1,
      subtotal: activeCheckoutConfig.subtotal,
      taxes: activeCheckoutConfig.taxes,
      totalAmount: netAmount,
      status: 'accepted', // Automatically approved by Super Admin ledger
      paymentMethod: method,
      paymentStatus: 'paid',
      bookingDate: new Date().toLocaleDateString('en-IN', {
        day: 'numeric',
        month: 'short',
        year: 'numeric'
      }) + ' ' + new Date().toLocaleTimeString('en-IN', {
        hour: '2-digit',
        minute: '2-digit'
      }),
      qrCodeValue: `VSP-QR-PASS-${focusedProperty.id.toUpperCase()}-${Math.floor(1000 + Math.random() * 9000)}`
    };

    setBookings(prev => [generated, ...prev]);
    setConfirmedBooking(generated);
    setActiveCheckoutConfig(null);
  };

  // Reschedule & Cancel Bookings logic
  const handleCancelBooking = (bookingId: string) => {
    setBookings(prev => prev.map(b => b.id === bookingId ? { ...b, status: 'cancelled', paymentStatus: 'refunded' } : b));
  };

  const handleRescheduleBooking = (bookingId: string, newDate: string, newSlot: string) => {
    setBookings(prev => prev.map(b => b.id === bookingId ? { ...b, date: newDate, timeSlot: newSlot } : b));
  };

  // 11. Property insertions & mod logs by User
  const handleAddProperty = (property: Property) => {
    setProperties(prev => [property, ...prev]);
  };

  const handleUpdateProperty = (property: Property) => {
    setProperties(prev => prev.map(p => p.id === property.id ? property : p));
  };

  const handleDeleteProperty = (id: string) => {
    setProperties(prev => prev.filter(p => p.id !== id));
  };

  // 12. Verification queues managed by Super Admin
  const handleVerifyProperty = (propertyId: string, verify: boolean) => {
    setProperties(prev => prev.map(p => p.id === propertyId ? { ...p, isVerified: verify } : p));
  };

  const handleUpdateBookingStatus = (bookingId: string, status: BookingStatus) => {
    setBookings(prev => prev.map(b => b.id === bookingId ? { ...b, status: status } : b));
  };

  const handleLogOut = () => {
    setIsAuthenticated(false);
    setActiveProfile(null);
    setConfirmedBooking(null);
    setFocusedProperty(null);
    setActiveCheckoutConfig(null);
  };

  // ================= RENDER PATHS =================
  if (!isAuthenticated || !activeProfile) {
    return <AuthFlow onCompleteAuth={handleAuthComplete} />;
  }

  return (
    <div className="min-h-screen bg-slate-50 text-slate-900 font-sans selection:bg-indigo-600 selection:text-white antialiased">
      
      {/* Simulation level Switcher bar */}
      <RoleSwitcher currentProfile={activeProfile} onChangeRole={handleRoleChange} />

      {/* Main Top Header */}
      <header className="bg-white border-b border-slate-100 shadow-xs sticky top-0 z-40">
        <div className="max-w-7xl mx-auto px-4 sm:px-6 lg:px-8 py-4 flex items-center justify-between">
          
          <div className="flex items-center gap-2.5">
            <div className="h-9 w-9 rounded-xl bg-indigo-600 flex items-center justify-center text-white shadow-md font-sans font-black">
              VSP
            </div>
            <div>
              <h1 className="font-sans font-extrabold text-base text-slate-900 tracking-tight flex items-center gap-1.5">
                <span>VSP COSPACE</span>
                <span className="text-[10px] bg-indigo-50 border border-indigo-200 text-indigo-700 px-1.5 py-0.5 rounded font-bold font-mono">2.0</span>
              </h1>
              <p className="text-[9px] text-slate-500 font-bold uppercase tracking-wider font-mono">Real Estate & Coworking Hub</p>
            </div>
          </div>

          {/* User Specific View Switcher Tabs */}
          {activeProfile.role === 'User' && !focusedProperty && !confirmedBooking && (
            <div className="flex items-center gap-1.5 bg-slate-100 p-1.5 rounded-2xl">
              <button
                id="tab-catalog-btn"
                onClick={() => setUserActiveView('catalog')}
                className={`flex items-center gap-1.5 px-4 py-2 rounded-xl text-xs font-bold transition-all cursor-pointer ${
                  userActiveView === 'catalog' 
                    ? 'bg-white text-slate-950 shadow-sm' 
                    : 'text-slate-500 hover:text-slate-800'
                }`}
              >
                <Search size={13} />
                <span>Browse Listings</span>
              </button>
              
              <button
                id="tab-dashboard-btn"
                onClick={() => setUserActiveView('dashboard')}
                className={`flex items-center gap-1.5 px-4 py-2 rounded-xl text-xs font-bold transition-all cursor-pointer ${
                  userActiveView === 'dashboard' 
                    ? 'bg-white text-slate-950 shadow-sm' 
                    : 'text-slate-500 hover:text-slate-800'
                }`}
              >
                <LayoutDashboard size={13} />
                <span>My Workspace Dashboard</span>
              </button>
            </div>
          )}

          {/* User details and log out button */}
          <div className="flex items-center gap-3">
            <div className="hidden md:flex flex-col text-right">
              <span className="text-xs font-bold text-slate-850">{activeProfile.name}</span>
              <span className="text-[9px] font-mono font-bold text-slate-455">Role: {activeProfile.role}</span>
            </div>
            
            <button
              onClick={handleLogOut}
              className="p-2 border hover:bg-rose-50 hover:border-rose-200 text-slate-450 hover:text-rose-650 rounded-xl transition-colors cursor-pointer"
              title="Sign Out Session"
            >
              <LogOut size={14} />
            </button>
          </div>

        </div>
      </header>

      {/* Main Container Stage */}
      <main className="max-w-7xl mx-auto px-4 sm:px-6 lg:px-8 py-6 relative">

        {/* ================= USER ROLE VIEWPORT ================= */}
        {activeProfile.role === 'User' && (
          <div className="space-y-6">
            
            {/* 1. Checkout confirmation Screen State */}
            {confirmedBooking ? (
              <BookingConfirmationScreen 
                booking={confirmedBooking}
                property={properties.find(p => p.id === confirmedBooking.propertyId) || properties[0]}
                onGoToMyBookings={() => {
                  setConfirmedBooking(null);
                  setFocusedProperty(null);
                  setUserActiveView('dashboard');
                }}
              />
            ) : focusedProperty ? (
              /* 2. Focused Detailed View Screen State */
              <PropertyDetailsView
                property={focusedProperty}
                onBackToList={() => setFocusedProperty(null)}
                onInitiateBooking={handleInitiateBooking}
                currentProfile={activeProfile}
              />
            ) : userActiveView === 'catalog' ? (
              /* 3. Catalog Listings Screen State */
              <div className="space-y-6">
                
                {/* Advanced Multi-Tiered Search Filters */}
                <PropertySearchFilters
                  searchQuery={searchQuery}
                  setSearchQuery={setSearchQuery}
                  selectedCategory={selectedCategory}
                  setSelectedCategory={setSelectedCategory}
                  selectedSubtype={selectedSubtype}
                  setSelectedSubtype={setSelectedSubtype}
                  
                  selectedCountry={selectedCountry}
                  setSelectedCountry={setSelectedCountry}
                  selectedState={selectedState}
                  setSelectedState={setSelectedState}
                  selectedCity={selectedCity}
                  setSelectedCity={setSelectedCity}
                  selectedArea={selectedArea}
                  setSelectedArea={setSelectedArea}
                  
                  capacityFilter={capacityFilter}
                  setCapacityFilter={setCapacityFilter}
                  budgetMax={budgetMax}
                  setBudgetMax={setBudgetMax}
                  selectedAmenities={selectedAmenities}
                  toggleAmenity={handleToggleAmenity}
                  
                  filterVerifiedOnly={filterVerifiedOnly}
                  setFilterVerifiedOnly={setFilterVerifiedOnly}
                  filterFeaturedOnly={filterFeaturedOnly}
                  setFilterFeaturedOnly={setFilterFeaturedOnly}
                  filterPremiumOnly={filterPremiumOnly}
                  setFilterPremiumOnly={setFilterPremiumOnly}
                  
                  showAdvanced={showAdvanced}
                  setShowAdvanced={setShowAdvanced}

                  comparisonCount={comparedProperties.length}
                  onOpenComparison={() => setShowComparisonBox(true)}
                />

                {/* Properties Cards Grid Block (Step 4) */}
                <div className="space-y-4">
                  <div className="flex justify-between items-center">
                    <h3 className="text-xs font-bold uppercase tracking-wider text-slate-400 font-mono">
                      Verified Portfolio Catalog ({filteredProperties.length} matches found)
                    </h3>
                  </div>

                  {filteredProperties.length === 0 ? (
                    <div className="bg-white border text-center py-12 rounded-3xl max-w-md mx-auto space-y-3.5 shadow-sm">
                      <span className="text-4xl block">🔍</span>
                      <div>
                        <h4 className="font-bold text-slate-800 text-sm">No Matching Properties</h4>
                        <p className="text-xs text-slate-500 mt-1 max-w-xs mx-auto">
                          We didn't locate listings on those filters. Try enlarging the Pricing Limit or switching country.
                        </p>
                      </div>
                    </div>
                  ) : (
                    <div id="catalog-properties-grid" className="grid grid-cols-1 sm:grid-cols-2 lg:grid-cols-3 gap-6 animate-zoomIn">
                      {filteredProperties.map((prop) => (
                        <div key={prop.id} className="relative">
                          {/* Floating Favorite heart marker */}
                          <button
                            onClick={(e) => {
                              e.stopPropagation();
                              handleToggleFavorite(prop.id);
                            }}
                            className="absolute top-3 right-12 z-20 p-1.5 rounded-full bg-white/90 hover:bg-white text-rose-500 hover:text-rose-600 shadow-sm cursor-pointer"
                            title="Heart Favorite"
                          >
                            <Heart size={13} className={favorites.includes(prop.id) ? 'fill-current' : ''} />
                          </button>

                          <PropertyCard
                            property={prop}
                            onViewDetails={(p) => setFocusedProperty(p)}
                            isCompared={comparedProperties.some(c => c.id === prop.id)}
                            onToggleCompare={() => handleToggleComparison(prop)}
                          />
                        </div>
                      ))}
                    </div>
                  )}
                </div>

              </div>
            ) : (
              /* 4. Unified Interactive User Dashboard (Step 12 Manage, sell properties, buy reviews) */
              <UserDashboard
                currentProfile={activeProfile!}
                properties={properties}
                bookings={bookings}
                favorites={favorites}
                inquiries={inquiries}
                onAddProperty={handleAddProperty}
                onUpdateProperty={handleUpdateProperty}
                onDeleteProperty={handleDeleteProperty}
                onCancelBooking={handleCancelBooking}
                onRescheduleBooking={handleRescheduleBooking}
                onRemoveFavorite={handleToggleFavorite}
                onAddInquiry={(inq) => setInquiries(prev => [inq, ...prev])}
                onViewDetails={(p) => setFocusedProperty(p)}
                onUpdateProfile={(updatedProfile) => setActiveProfile(updatedProfile)}
              />
            )}

          </div>
        )}

        {/* ================= SUPER ADMIN ROLE VIEWPORT ================= */}
        {activeProfile.role === 'Super Admin' && (
          <div className="space-y-6">
            <div className="bg-slate-900 border border-slate-800 text-white rounded-3xl p-6 shadow-xl flex flex-col md:flex-row justify-between items-start md:items-center gap-4 animate-scaleUp">
              <div>
                <h2 className="text-lg font-bold tracking-tight text-slate-100 font-sans flex items-center gap-2">
                  <ShieldCheck className="text-rose-500 shrink-0" size={20} />
                  <span>Platform Super Administration Authority</span>
                </h2>
                <p className="text-xs text-slate-400 mt-1 max-w-2xl leading-relaxed">
                  Manage the full lifecycle of properties, verify compliance uploads, process tax transactions, authorize VIP client ranks, and check graphical occupancy segment reports.
                </p>
              </div>
            </div>

            <AdminDashboard
              properties={properties}
              bookings={bookings}
              users={[
                {
                  id: 'usr-1',
                  firstName: 'Kunal',
                  lastName: 'Shah',
                  name: 'Kunal Shah',
                  email: 'kunal@credstory.com',
                  phone: '+91 99887 76655',
                  role: 'User',
                  company: 'CRED Story Ltd',
                  country: 'India',
                  city: 'Hyderabad',
                  createdAt: '2026-06-12'
                },
                {
                  id: 'usr-2',
                  firstName: 'Shaik',
                  lastName: 'Shareef',
                  name: 'Shaik Shareef',
                  email: 'shaikshareef2845@gmail.com',
                  phone: '+91 99887 76655',
                  role: 'User',
                  country: 'India',
                  city: 'Hyderabad',
                  createdAt: '2026-06-15'
                },
                {
                  id: 'usr-3',
                  firstName: 'John',
                  lastName: 'Miller',
                  name: 'John Miller',
                  email: 'john.miller@millergroup.com',
                  phone: '+1 (512) 555-0199',
                  role: 'User',
                  country: 'USA',
                  city: 'Austin',
                  createdAt: '2026-04-10'
                }
              ]}
              onVerifyProperty={handleVerifyProperty}
              onUpdateBookingStatus={handleUpdateBookingStatus}
            />
          </div>
        )}

      </main>

      {/* ================= LAYOUT MODALS PORTAL ================= */}

      {/* 1. Global Booking Summary & Payment Gateway Simulator (Step 9 & 10) */}
      {focusedProperty && activeCheckoutConfig && (
        <BookingSummaryModal
          property={focusedProperty}
          bookingConfig={activeCheckoutConfig}
          onClose={() => setActiveCheckoutConfig(null)}
          onPaymentSuccess={handlePaymentSuccess}
        />
      )}

      {/* 2. Side-by-Side Comparison Box Modal */}
      {showComparisonBox && (
        <ComparisonModal
          properties={comparedProperties}
          onClose={() => setShowComparisonBox(false)}
          onRemove={(id) => setComparedProperties(prev => prev.filter(c => c.id !== id))}
        />
      )}

    </div>
  );
}
