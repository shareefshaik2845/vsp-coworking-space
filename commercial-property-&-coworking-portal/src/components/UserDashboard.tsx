import React, { useState, useTransition } from 'react';
import { Property, Booking, Inquiry, UserProfile, PropertyCategory, PropertySubtype, RentalDuration, BookingStatus } from '../types';
import { LOCATION_STRUCTURE, AMENITIES_LIST } from '../data/mockData';
import { 
  Building, Calendar, Clock, CreditCard, FileText, Heart, MapPin, 
  Trash2, User, Users, CheckCircle, Plus, Eye, Key, Shield, ArrowUpRight, 
  Tag, Image, FileBadge, Send, Download, AlertCircle, RefreshCw, X, ShieldAlert, Award, Landmark
} from 'lucide-react';

interface UserDashboardProps {
  currentProfile: UserProfile;
  properties: Property[];
  bookings: Booking[];
  inquiries: Inquiry[];
  favorites: string[];
  onAddProperty: (property: Property) => void;
  onUpdateProperty: (property: Property) => void;
  onDeleteProperty: (id: string) => void;
  onCancelBooking: (bookingId: string) => void;
  onRescheduleBooking: (bookingId: string, newDate: string, newSlot: string) => void;
  onRemoveFavorite: (id: string) => void;
  onAddInquiry: (inquiry: Inquiry) => void;
  onViewDetails: (property: Property) => void;
  onUpdateProfile?: (profile: UserProfile) => void;
}

export default function UserDashboard({
  currentProfile,
  properties,
  bookings,
  inquiries,
  favorites,
  onAddProperty,
  onUpdateProperty,
  onDeleteProperty,
  onCancelBooking,
  onRescheduleBooking,
  onRemoveFavorite,
  onAddInquiry,
  onViewDetails,
  onUpdateProfile
}: UserDashboardProps) {
  
  const [activeTab, setActiveTab] = useState<'bookings' | 'listings' | 'add_property' | 'favorites' | 'transactions' | 'subscriptions'>('bookings');
  const [isPending, startTransition] = useTransition();

  // Dialog / Edit states
  const [selectedBookingForAction, setSelectedBookingForAction] = useState<Booking | null>(null);
  const [rescheduleDate, setRescheduleDate] = useState('2026-06-25');
  const [rescheduleSlot, setRescheduleSlot] = useState('10:00 AM - 11:00 AM');
  const [rescheduleSuccess, setRescheduleSuccess] = useState(false);
  const [invoiceForBooking, setInvoiceForBooking] = useState<Booking | null>(null);

  // Fully Interactive Subscription States
  const [billingCycle, setBillingCycle] = useState<'monthly' | 'yearly'>('monthly');
  const [checkoutPlan, setCheckoutPlan] = useState<'Free' | 'Executive Pass' | 'Corporate VIP' | null>(null);
  const [checkoutPaymentMethod, setCheckoutPaymentMethod] = useState<'UPI' | 'Credit Card' | 'Net Banking'>('UPI');
  const [paymentCardNumber, setPaymentCardNumber] = useState('');
  const [paymentUpiId, setPaymentUpiId] = useState('');
  const [submittingUpgrade, setSubmittingUpgrade] = useState(false);
  const [upgradeMessage, setUpgradeMessage] = useState('');

  // New Property Form parameters
  const [title, setTitle] = useState('');
  const [address, setAddress] = useState('');
  const [country, setCountry] = useState<'USA' | 'India'>('India');
  const [stateRegion, setStateRegion] = useState('Hyderabad');
  const [cityField, setCityField] = useState('Hyderabad');
  const [areaField, setAreaField] = useState('Gachibowli');
  const [category, setCategory] = useState<PropertyCategory>('coworking');
  const [subtype, setSubtype] = useState<PropertySubtype>('Hot Desk');
  const [price, setPrice] = useState<number>(500);
  const [capacity, setCapacity] = useState<number>(10);
  const [description, setDescription] = useState('');
  const [formAmenities, setFormAmenities] = useState<string[]>(['WiFi', 'Air Conditioning']);
  const [imagePlaceholder, setImagePlaceholder] = useState('https://images.unsplash.com/photo-1497215728101-856f4ea42174?auto=format&fit=crop&w=800&q=80');
  
  const [documentName, setDocumentName] = useState('VSP_OWNERSHIP_PROOF.pdf');
  const [docUploadState, setDocUploadState] = useState<'idle' | 'uploaded'>('idle');
  const [mediaUploadState, setMediaUploadState] = useState<'idle' | 'uploaded'>('idle');
  const [submitSuccess, setSubmitSuccess] = useState(false);

  // Filter listings submitted specifically by this user profile
  const myProperties = properties.filter(p => p.ownerId === currentProfile.id);
  const myBookings = bookings.filter(b => b.userId === currentProfile.id || b.userEmail === currentProfile.email);
  const favProperties = properties.filter(p => favorites.includes(p.id));
  
  // Calculate analytics for User Dashboard header summary
  const totalMyProperties = myProperties.length;
  const verifiedPropertiesCount = myProperties.filter(p => p.isVerified).length;
  const activeBookingsCount = myBookings.filter(b => b.status === 'accepted' || b.status === 'pending').length;
  
  const totalInvestment = myBookings
    .filter(b => b.paymentStatus === 'paid' && b.status !== 'cancelled')
    .reduce((sum, b) => sum + b.totalAmount, 0);

  // Handle location changes inside form to sync with metadata.json
  const handleCountryChoice = (countrySelected: 'USA' | 'India') => {
    setCountry(countrySelected);
    if (countrySelected === 'USA') {
      setStateRegion('Texas');
      setCityField('Houston');
      setAreaField('Downtown');
    } else {
      setStateRegion('Hyderabad');
      setCityField('Hyderabad');
      setAreaField('Gachibowli');
    }
  };

  const syncSubtypeDefault = (categorySelected: PropertyCategory) => {
    setCategory(categorySelected);
    if (categorySelected === 'buy_residential') {
      setSubtype('Apartment');
      setPrice(8500000); // RS 85 L
    } else if (categorySelected === 'buy_commercial') {
      setSubtype('Office Space');
      setPrice(22000000); // RS 2.2 Cr
    } else if (categorySelected === 'rent_commercial') {
      setSubtype('Office Spaces');
      setPrice(45000); // ₹45k / Month
    } else {
      setSubtype('Hot Desk');
      setPrice(150); // RS 150/hour
    }
  };

  // Toggle amenity in local form state
  const handleToggleFormAmenity = (am: string) => {
    setFormAmenities(prev => 
      prev.includes(am) ? prev.filter(x => x !== am) : [...prev, am]
    );
  };

  // Submit property listing
  const handleAddPropertySubmit = (e: React.FormEvent) => {
    e.preventDefault();
    if (!title || !address || !description) {
      alert('Kindly fill in the title, local address, and property brief.');
      return;
    }

    startTransition(() => {
      const isCountryIndia = country === 'India';
      const newProperty: Property = {
        id: `user-prop-${Date.now()}`,
        name: title,
        address,
        country,
        state: stateRegion,
        city: cityField,
        area: areaField,
        category,
        subtype,
        seatingCapacity: category === 'coworking' || subtype === 'Office Spaces' ? capacity : undefined,
        price: Number(price),
        rating: 5.0,
        image: imagePlaceholder,
        images: [imagePlaceholder, 'https://images.unsplash.com/photo-1497366216548-37526070297c?auto=format&fit=crop&w=800&q=80'],
        description,
        amenities: formAmenities,
        isVerified: false, // Default pending Super Admin approval
        ownerName: `${currentProfile.firstName} ${currentProfile.lastName}`,
        ownerEmail: currentProfile.email,
        ownerPhone: currentProfile.phone || '+91 99000 11223',
        ownerId: currentProfile.id,
        createdAt: new Date().toISOString().split('T')[0],
        documentUrl: docUploadState === 'uploaded' ? documentName : undefined
      };

      onAddProperty(newProperty);
      setSubmitSuccess(true);
      
      // Reset form variables
      setTitle('');
      setAddress('');
      setDescription('');
      setTimeout(() => {
        setSubmitSuccess(false);
        setActiveTab('listings');
      }, 1500);
    });
  };

  return (
    <div className="space-y-6 pt-3 animate-fadeIn">
      
      {/* Upper overview metrics widgets */}
      <div className="grid grid-cols-2 md:grid-cols-4 gap-4">
        
        <div className="bg-white border border-slate-100 rounded-2xl p-5 shadow-xs flex items-center gap-4 hover:shadow-md transition-all">
          <div className="h-10 w-10 rounded-full bg-indigo-50 text-indigo-600 flex items-center justify-center font-bold text-lg">
            🔑
          </div>
          <div>
            <span className="text-[10px] uppercase font-bold text-slate-400 block tracking-wider">Active Bookings</span>
            <span className="text-xl font-bold text-slate-800">{activeBookingsCount} spots</span>
          </div>
        </div>

        <div className="bg-white border border-slate-100 rounded-2xl p-5 shadow-xs flex items-center gap-4 hover:shadow-md transition-all">
          <div className="h-10 w-10 rounded-full bg-emerald-50 text-emerald-600 flex items-center justify-center font-bold text-lg">
            🏡
          </div>
          <div>
            <span className="text-[10px] uppercase font-bold text-slate-400 block tracking-wider">Invested Capital</span>
            <span className="text-xl font-bold text-slate-800 font-mono">
              {myBookings[0]?.paymentMethod === 'Credit Card' ? '$' : '₹'}
              {totalInvestment.toLocaleString()}
            </span>
          </div>
        </div>

        <div className="bg-white border border-slate-100 rounded-2xl p-5 shadow-xs flex items-center gap-4 hover:shadow-md transition-all">
          <div className="h-10 w-10 rounded-full bg-amber-50 text-amber-600 flex items-center justify-center font-bold text-lg">
            🏢
          </div>
          <div>
            <span className="text-[10px] uppercase font-bold text-slate-400 block tracking-wider">My Listings</span>
            <span className="text-xl font-bold text-slate-800">{totalMyProperties} listed</span>
          </div>
        </div>

        <div className="bg-white border border-slate-100 rounded-2xl p-5 shadow-xs flex items-center gap-4 hover:shadow-md transition-all">
          <div className="h-10 w-10 rounded-full bg-indigo-50 text-indigo-600 flex items-center justify-center font-bold text-lg">
            🛡️
          </div>
          <div>
            <span className="text-[10px] uppercase font-bold text-slate-400 block tracking-wider">Verified Assets</span>
            <span className="text-xl font-bold text-slate-800">
              {verifiedPropertiesCount} / {totalMyProperties}
            </span>
          </div>
        </div>

      </div>

      {/* Main Body with Tabs structure */}
      <div className="bg-white rounded-2xl border border-slate-150 overflow-hidden shadow-sm">
        
        {/* Navigation Tabs Header */}
        <div className="bg-slate-50 border-b border-slate-150 px-6 py-2.5 flex flex-wrap gap-2 items-center justify-between">
          <div className="flex gap-1.5 flex-wrap">
            <button
              onClick={() => setActiveTab('bookings')}
              className={`flex items-center gap-1.5 px-3 py-2 rounded-xl text-xs font-bold transition-all cursor-pointer ${
                activeTab === 'bookings'
                  ? 'bg-indigo-600 text-white shadow-sm'
                  : 'text-slate-600 hover:text-slate-900 bg-white/40 hover:bg-white'
              }`}
            >
              <Calendar size={13} />
              <span>Workspace Bookings</span>
            </button>

            <button
              onClick={() => setActiveTab('listings')}
              className={`flex items-center gap-1.5 px-3 py-2 rounded-xl text-xs font-bold transition-all cursor-pointer ${
                activeTab === 'listings'
                  ? 'bg-indigo-600 text-white shadow-sm'
                  : 'text-slate-600 hover:text-slate-900 bg-white/40 hover:bg-white'
              }`}
            >
              <Building size={13} />
              <span>My Properties</span>
            </button>

            <button
              onClick={() => setActiveTab('add_property')}
              className={`flex items-center gap-1.5 px-3 py-2 rounded-xl text-xs font-bold transition-all cursor-pointer ${
                activeTab === 'add_property'
                  ? 'bg-indigo-600 text-white shadow-sm'
                  : 'text-slate-600 hover:text-slate-900 bg-white/40 hover:bg-white'
              }`}
            >
              <Plus size={13} />
              <span>Sell/Rent Out Property</span>
            </button>

            <button
              onClick={() => setActiveTab('favorites')}
              className={`flex items-center gap-1.5 px-3 py-2 rounded-xl text-xs font-bold transition-all cursor-pointer ${
                activeTab === 'favorites'
                  ? 'bg-indigo-600 text-white shadow-sm'
                  : 'text-slate-600 hover:text-slate-900 bg-white/40 hover:bg-white'
              }`}
            >
              <Heart size={13} className="fill-current text-rose-450" />
              <span>Saved Favorites</span>
            </button>

            <button
              id="user-tab-transactions"
              onClick={() => setActiveTab('transactions')}
              className={`flex items-center gap-1.5 px-3 py-2 rounded-xl text-xs font-bold transition-all cursor-pointer ${
                activeTab === 'transactions'
                  ? 'bg-indigo-600 text-white shadow-sm'
                  : 'text-slate-600 hover:text-slate-900 bg-white/40 hover:bg-white'
              }`}
            >
              <CreditCard size={13} />
              <span>Transaction Log</span>
            </button>

            <button
              id="user-tab-subscriptions"
              onClick={() => setActiveTab('subscriptions')}
              className={`flex items-center gap-1.5 px-3 py-2 rounded-xl text-xs font-bold transition-all cursor-pointer ${
                activeTab === 'subscriptions'
                  ? 'bg-indigo-600 text-white shadow-sm'
                  : 'text-slate-600 hover:text-slate-900 bg-white/40 hover:bg-white'
              }`}
            >
              <Award size={13} className="text-amber-550" />
              <span>Subscription Plans</span>
            </button>
          </div>

          <div className="text-xs text-slate-400 font-mono hidden lg:inline">
            Logged: {currentProfile.email}
          </div>
        </div>

        {/* Tab contents block */}
        <div className="p-6">

          {/* 1. COWORKING WORKSPACE BOOKINGS TAB */}
          {activeTab === 'bookings' && (
            <div className="space-y-4">
              <div className="flex justify-between items-center pb-2 border-b border-slate-100">
                <h3 className="font-sans font-bold text-sm text-slate-800">
                  Active Desks & Private Cabin Reservations
                </h3>
                <span className="text-[10px] text-slate-400">Total processed logs: {myBookings.length}</span>
              </div>

              {myBookings.length === 0 ? (
                <div className="text-center py-10 space-y-3">
                  <span className="text-4xl block">🗓️</span>
                  <h4 className="font-semibold text-slate-800 text-sm">No Active Space Reservations</h4>
                  <p className="text-xs text-slate-550 max-w-sm mx-auto">
                    You haven't reserved any coworking desks, cabins, or conference halls yet. Check our coworking search catalog to secure a slot.
                  </p>
                </div>
              ) : (
                <div className="grid grid-cols-1 md:grid-cols-2 gap-4">
                  {myBookings.map((b) => (
                    <div 
                      key={b.id} 
                      className="bg-slate-50 rounded-2xl border border-slate-150 p-4 relative group flex flex-col justify-between"
                    >
                      <div>
                        {/* Upper line */}
                        <div className="flex justify-between items-start gap-2 mb-2">
                          <div>
                            <span className="text-[9px] font-bold text-indigo-700 bg-indigo-50 px-2 py-0.5 rounded font-mono mr-1">
                              {b.id}
                            </span>
                            <span className="text-xs text-slate-500 font-medium">Booked on {b.bookingDate.split(' ')[0]}</span>
                          </div>
                          
                          <span className={`px-2 py-0.5 rounded text-[10px] font-bold ${
                            b.status === 'accepted' ? 'bg-emerald-50 text-emerald-700' :
                            b.status === 'pending' ? 'bg-amber-50 text-amber-700' : 'bg-rose-50 text-rose-700'
                          }`}>
                            {b.status.toUpperCase()}
                          </span>
                        </div>

                        {/* Title and location */}
                        <h4 className="font-bold text-slate-800 text-xs sm:text-sm line-clamp-1">
                          {b.propertyName}
                        </h4>
                        
                        <p className="text-[11px] text-slate-500 flex items-center gap-1 mt-1 truncate">
                          <MapPin size={11} className="text-slate-400 shrink-0" />
                          <span>{b.propertyAddress}</span>
                        </p>

                        {/* Slot detail */}
                        <div className="mt-3 grid grid-cols-2 gap-2 bg-white p-2.5 rounded-lg border border-slate-150 text-[11px]">
                          <div className="flex items-center gap-1.5 text-slate-600">
                            <Calendar size={12} className="text-indigo-500" />
                            <span>{b.date}</span>
                          </div>
                          <div className="flex items-center gap-1.5 text-slate-600 truncate">
                            <Clock size={12} className="text-indigo-500" />
                            <span className="truncate">{b.timeSlot}</span>
                          </div>
                        </div>
                      </div>

                      {/* Interactive Actions line */}
                      <div className="flex items-center justify-between mt-4 pt-3 border-t border-slate-205/60">
                        <div className="text-xs">
                          <span className="text-slate-500 block text-[9px] uppercase font-bold">Total Paid</span>
                          <span className="font-bold text-indigo-600 font-mono">
                            {b.paymentMethod === 'Credit Card' ? '$' : '₹'}{b.totalAmount.toLocaleString()}
                          </span>
                        </div>

                        <div className="flex gap-1.5">
                          {/* Invoice callback */}
                          <button
                            onClick={() => setInvoiceForBooking(b)}
                            className="p-1.5 rounded bg-white hover:bg-slate-100 border border-slate-250 text-slate-700 hover:text-slate-900 transition-all cursor-pointer"
                            title="Generate Invoice Receipt"
                          >
                            <FileText size={12} />
                          </button>

                          {/* Reschedule Button */}
                          {b.status !== 'cancelled' && b.status !== 'rejected' && (
                            <button
                              onClick={() => {
                                setSelectedBookingForAction(b);
                                setRescheduleDate(b.date);
                                setRescheduleSlot(b.timeSlot);
                                setRescheduleSuccess(false);
                              }}
                              className="px-2 py-1.5 bg-indigo-50 hover:bg-indigo-100 text-indigo-800 rounded font-bold text-[10px] transition-all cursor-pointer"
                            >
                              Reschedule
                            </button>
                          )}

                          {/* Cancel Button */}
                          {b.status !== 'cancelled' && b.status !== 'rejected' && (
                            <button
                              onClick={() => {
                                if(confirm('Are you certain you wish to cancel this slot booking under the Refund policy?')) {
                                  onCancelBooking(b.id);
                                }
                              }}
                              className="px-2 py-1.5 bg-rose-50 hover:bg-rose-100 text-rose-800 rounded font-bold text-[10px] transition-all cursor-pointer"
                            >
                              Cancel Spot
                            </button>
                          )}
                        </div>
                      </div>

                    </div>
                  ))}
                </div>
              )}
            </div>
          )}

          {/* 2. MY IN-PLATFORM LANDLORDS / SELL LISTINGS TAB */}
          {activeTab === 'listings' && (
            <div className="space-y-4">
              <div className="flex justify-between items-center pb-2 border-b border-slate-100">
                <div>
                  <h3 className="font-sans font-bold text-sm text-slate-800">
                    My Published / Submitted Properties For Sale or Lease
                  </h3>
                  <p className="text-[11px] text-slate-500">
                    All added properties go directly to the Super Admin queue where they are analyzed.
                  </p>
                </div>
                <button
                  onClick={() => setActiveTab('add_property')}
                  className="flex items-center gap-1 px-3 py-1.5 bg-indigo-600 hover:bg-indigo-700 text-white rounded-lg text-xs font-bold cursor-pointer transition-all"
                >
                  <Plus size={13} />
                  <span>Lease or Sell New</span>
                </button>
              </div>

              {myProperties.length === 0 ? (
                <div className="text-center py-10 space-y-3">
                  <span className="text-4xl block">🏗️</span>
                  <h4 className="font-semibold text-slate-800 text-sm">No Active Property Listings</h4>
                  <p className="text-xs text-slate-550 max-w-sm mx-auto">
                    You haven't added any real estate assets or commercial structures yet. List a property for verification now.
                  </p>
                </div>
              ) : (
                <div className="grid grid-cols-1 md:grid-cols-2 lg:grid-cols-3 gap-4">
                  {myProperties.map((p) => (
                    <div key={p.id} className="bg-white rounded-2xl border border-slate-150 p-3.5 space-y-3.5 relative flex flex-col justify-between hover:shadow-md transition-all">
                      <div>
                        {/* Status Label header */}
                        <div className="flex justify-between items-center mb-1">
                          <span className={`px-2 py-0.5 rounded text-[9px] font-extrabold uppercase font-mono ${
                            p.isVerified ? 'bg-emerald-100 text-emerald-800' : 'bg-amber-100 text-amber-800'
                          }`}>
                            {p.isVerified ? '✓ Published Live' : '★ Pending Admin Review'}
                          </span>
                          
                          <div className="flex gap-1">
                            <button
                              onClick={() => {
                                if(confirm('Are you sure you want to completely erase this listing from search records?')) {
                                  onDeleteProperty(p.id);
                                }
                              }}
                              className="p-1 hover:bg-rose-50 text-slate-400 hover:text-rose-600 rounded transition-colors cursor-pointer"
                              title="Delete Listing"
                            >
                              <Trash2 size={12} />
                            </button>
                          </div>
                        </div>

                        <img 
                          src={p.image} 
                          alt={p.name} 
                          className="w-full h-24 object-cover rounded-lg border bg-slate-50 mb-2 truncate"
                        />

                        <h4 className="font-bold text-slate-800 text-xs sm:text-sm line-clamp-1">{p.name}</h4>
                        <span className="text-[10px] text-slate-400 font-mono uppercase tracking-wider block mt-0.5">
                          {p.category.replace('_', ' ')} • {p.subtype}
                        </span>
                        
                        <p className="text-[11px] text-slate-450 truncate flex items-center gap-1 pt-1">
                          <MapPin size={11} className="shrink-0 text-slate-400" />
                          <span>{p.address}, {p.area && `${p.area}, `}{p.city}</span>
                        </p>

                        <div className="bg-slate-50 p-2 rounded-lg text-[11px] mt-2 border flex justify-between items-center font-mono font-medium">
                          <span className="text-slate-500">Valuation:</span>
                          <span className="text-emerald-700 font-bold">
                            {p.country === 'USA' ? '$' : '₹'}{p.price.toLocaleString()}
                          </span>
                        </div>
                      </div>

                      {/* Lead / site inquiries checklist inside card */}
                      <div className="pt-2.5 border-t border-slate-100 space-y-1.5">
                        <span className="text-[9px] font-bold uppercase tracking-wider text-slate-400 block">Prospect Site visits</span>
                        
                        {inquiries.filter(i => i.propertyId === p.id).length === 0 ? (
                          <span className="text-[10px] text-slate-400 italic block">No active inquiries booked yet</span>
                        ) : (
                          <div className="space-y-1">
                            {inquiries.filter(i => i.propertyId === p.id).map(inq => (
                              <div key={inq.id} className="bg-indigo-50/50 p-1.5 rounded text-[10px] space-y-1 border border-indigo-150">
                                <div className="flex justify-between items-center text-slate-700">
                                  <span className="font-bold text-indigo-900">{inq.userName}</span>
                                  <span className="font-mono text-[8px] bg-indigo-100 text-indigo-800 px-1 rounded">
                                    {inq.category.replace('_', ' ')}
                                  </span>
                                </div>
                                <p className="text-slate-500 font-sans leading-tight italic">"{inq.message}"</p>
                                <div className="text-[8px] text-slate-400 flex justify-between font-mono pt-0.5">
                                  <span>📞 {inq.userPhone}</span>
                                  <span>{inq.preferredDate || 'No date'}</span>
                                </div>
                              </div>
                            ))}
                          </div>
                        )}
                      </div>

                      <div className="pt-2">
                        <button
                          onClick={() => onViewDetails(p)}
                          className="w-full text-center py-1 bg-slate-900 hover:bg-slate-800 text-white rounded text-[10px] font-bold transition-colors cursor-pointer"
                        >
                          View Listing Detail Page
                        </button>
                      </div>

                    </div>
                  ))}
                </div>
              )}
            </div>
          )}

          {/* 3. SUBMIT / SELL / LEASE OUT DOCK FORM */}
          {activeTab === 'add_property' && (
            <div className="space-y-5">
              <div className="border-b border-slate-100 pb-3">
                <h3 className="font-sans font-bold text-sm text-slate-800">
                  Lease Coworking Hub or Sell Residential/Commercial Property
                </h3>
                <p className="text-xs text-slate-500">
                  Upload legal ownership papers, local licenses and high fidelity photos. Our team will verify credentials.
                </p>
              </div>

              {submitSuccess ? (
                <div className="text-center py-10 space-y-3 animate-fadeIn">
                  <div className="h-12 w-12 rounded-full bg-emerald-50 text-emerald-600 flex items-center justify-center mx-auto text-xl font-bold border border-emerald-200">
                    ✓
                  </div>
                  <h4 className="font-bold text-slate-805 text-sm">Listing Successfully Sent to Audit Stack!</h4>
                  <p className="text-xs text-slate-500 max-w-sm mx-auto">
                    Your real estate parameters have been saved. Our auditors will review and publish within 2 hours.
                  </p>
                </div>
              ) : (
                <form onSubmit={handleAddPropertySubmit} className="space-y-5">
                  <div className="grid grid-cols-1 md:grid-cols-2 gap-4">
                    
                    {/* Title */}
                    <div className="space-y-1">
                      <label className="text-xs font-bold text-slate-600 block">Property / Office Complex Name</label>
                      <input
                        type="text"
                        value={title}
                        onChange={(e) => setTitle(e.target.value)}
                        className="w-full p-2.5 bg-slate-50 border border-slate-250 rounded-xl text-xs text-slate-800 focus:outline-none focus:bg-white focus:border-indigo-500"
                        placeholder="e.g. VSP Cyber heights Workspace, Prime Orchid Apartments"
                        required
                      />
                    </div>

                    {/* Category Selector */}
                    <div className="space-y-1">
                      <label className="text-xs font-bold text-slate-600 block">Offer Category Type</label>
                      <select
                        value={category}
                        onChange={(e) => syncSubtypeDefault(e.target.value as PropertyCategory)}
                        className="w-full p-2.5 bg-slate-50 border border-slate-250 rounded-xl text-xs text-slate-800 focus:outline-none focus:bg-white"
                      >
                        <option value="coworking">Coworking Space Booking Offering</option>
                        <option value="buy_residential">Buy Residential Property</option>
                        <option value="buy_commercial">Buy Commercial Asset</option>
                        <option value="rent_commercial">Lease/Rent Commercial Premises</option>
                      </select>
                    </div>

                    {/* Choose Country */}
                    <div className="space-y-1">
                      <label className="text-xs font-bold text-slate-600 block">Select Target Country</label>
                      <div className="grid grid-cols-2 gap-2">
                        <button
                          type="button"
                          onClick={() => handleCountryChoice('India')}
                          className={`py-2 text-xs font-bold border rounded-xl text-center cursor-pointer transition-all ${
                            country === 'India' ? 'bg-indigo-600 text-white border-indigo-600' : 'bg-slate-50 text-slate-700'
                          }`}
                        >
                          India 🇮🇳
                        </button>
                        <button
                          type="button"
                          onClick={() => handleCountryChoice('USA')}
                          className={`py-2 text-xs font-bold border rounded-xl text-center cursor-pointer transition-all ${
                            country === 'USA' ? 'bg-indigo-600 text-white border-indigo-600' : 'bg-slate-50 text-slate-700'
                          }`}
                        >
                          USA 🇺🇸
                        </button>
                      </div>
                    </div>

                    {/* Subtype Choice */}
                    <div className="space-y-1">
                      <label className="text-xs font-bold text-slate-600 block">Sub-Category Variant</label>
                      <select
                        value={subtype}
                        onChange={(e) => setSubtype(e.target.value as PropertySubtype)}
                        className="w-full p-2.5 bg-slate-50 border border-slate-250 rounded-xl text-xs text-slate-800 focus:outline-none focus:bg-white"
                      >
                        {category === 'buy_residential' && (
                          <>
                            <option value="Apartment">Apartment</option>
                            <option value="Villa">Villa</option>
                            <option value="Independent House">Independent House</option>
                            <option value="Plot">Plot</option>
                          </>
                        )}
                        {category === 'buy_commercial' && (
                          <>
                            <option value="Office Space">Office Space</option>
                            <option value="Commercial Building">Commercial Building</option>
                            <option value="Retail Shop">Retail Shop</option>
                            <option value="Warehouse">Warehouse</option>
                            <option value="Business Center">Business Center</option>
                            <option value="Commercial Plot">Commercial Plot</option>
                          </>
                        )}
                        {category === 'rent_commercial' && (
                          <>
                            <option value="Office Spaces">Office Spaces</option>
                            <option value="Coworking Spaces">Coworking Spaces</option>
                            <option value="Meeting Rooms">Meeting Rooms</option>
                            <option value="Conference Rooms">Conference Rooms</option>
                            <option value="Commercial Buildings">Commercial Buildings</option>
                            <option value="Retail Spaces">Retail Spaces</option>
                            <option value="Warehouses">Warehouses</option>
                            <option value="Business Centers">Business Centers</option>
                          </>
                        )}
                        {category === 'coworking' && (
                          <>
                            <option value="Hot Desk">Hot Desk</option>
                            <option value="Dedicated Desk">Dedicated Desk</option>
                            <option value="Private Cabin">Private Cabin</option>
                            <option value="Meeting Room">Meeting Room</option>
                            <option value="Conference Room">Conference Room</option>
                            <option value="Event Space">Event Space</option>
                          </>
                        )}
                      </select>
                    </div>

                    {/* Region Selector */}
                    <div className="space-y-1">
                      <label className="text-xs font-bold text-slate-600 block">State / Region Hub</label>
                      <select
                        value={stateRegion}
                        onChange={(e) => {
                          setStateRegion(e.target.value);
                          if (country === 'USA') {
                            setCityField((LOCATION_STRUCTURE.USA as any)[e.target.value]?.[0] || 'Houston');
                          } else {
                            setCityField(e.target.value);
                            setAreaField((LOCATION_STRUCTURE.India as any)[e.target.value]?.[0] || 'Gachibowli');
                          }
                        }}
                        className="w-full p-2.5 bg-slate-50 border border-slate-250 rounded-xl text-xs text-slate-800 focus:outline-none focus:bg-white"
                      >
                        {country === 'USA' ? (
                          <>
                            <option value="Texas">Texas</option>
                            <option value="Michigan">Michigan</option>
                          </>
                        ) : (
                          <>
                            <option value="Hyderabad">Hyderabad</option>
                            <option value="Bengaluru">Bengaluru</option>
                            <option value="Pune">Pune</option>
                            <option value="Delhi">Delhi</option>
                            <option value="Mumbai">Mumbai</option>
                          </>
                        )}
                      </select>
                    </div>

                    {/* Specific City OR Neighborhood Area fields */}
                    <div className="space-y-1">
                      <label className="text-xs font-bold text-slate-600 block">
                        {country === 'USA' ? 'City' : 'Neighborhood Area'}
                      </label>
                      <select
                        value={country === 'USA' ? cityField : areaField}
                        onChange={(e) => {
                          if (country === 'USA') {
                            setCityField(e.target.value);
                          } else {
                            setAreaField(e.target.value);
                          }
                        }}
                        className="w-full p-2.5 bg-slate-50 border border-slate-250 rounded-xl text-xs text-slate-800 focus:outline-none"
                      >
                        {country === 'USA' 
                          ? ((LOCATION_STRUCTURE.USA as any)[stateRegion] || []).map((c: string) => <option key={c} value={c}>{c}</option>)
                          : ((LOCATION_STRUCTURE.India as any)[stateRegion] || []).map((a: string) => <option key={a} value={a}>{a}</option>)
                        }
                      </select>
                    </div>

                    {/* Form Pricing */}
                    <div className="space-y-1">
                      <label className="text-xs font-bold text-slate-600 block">
                        Valuation / Offering price ({country === 'USA' ? 'USD $' : 'INR ₹'})
                      </label>
                      <input
                        type="number"
                        value={price}
                        onChange={(e) => setPrice(Number(e.target.value))}
                        className="w-full p-2.5 bg-slate-50 border border-slate-250 rounded-xl text-xs text-slate-805 focus:outline-none focus:bg-white"
                        placeholder="Price index value"
                        required
                      />
                    </div>

                    {/* Seating capacity */}
                    {(category === 'coworking' || subtype === 'Office Spaces') && (
                      <div className="space-y-1">
                        <label className="text-xs font-bold text-slate-600 block">Seating Capacity Limit</label>
                        <input
                          type="number"
                          value={capacity}
                          onChange={(e) => setCapacity(Number(e.target.value))}
                          className="w-full p-2.5 bg-slate-50 border border-slate-250 rounded-xl text-xs text-slate-800 focus:outline-none"
                          min={1}
                        />
                      </div>
                    )}

                  </div>

                  {/* Address */}
                  <div className="space-y-1">
                    <label className="text-xs font-bold text-slate-600 block">Complete Physical Street Address</label>
                    <input
                      type="text"
                      value={address}
                      onChange={(e) => setAddress(e.target.value)}
                      className="w-full p-2.5 bg-slate-50 border border-slate-250 rounded-xl text-xs text-slate-800 focus:outline-none focus:bg-white"
                      placeholder="e.g. 5th Corporate Block, Phase II, Technology Corridor District"
                      required
                    />
                  </div>

                  {/* Summary */}
                  <div className="space-y-1">
                    <label className="text-xs font-bold text-slate-600 block">Detailed Description & Specifications</label>
                    <textarea
                      value={description}
                      onChange={(e) => setDescription(e.target.value)}
                      className="w-full p-3 bg-slate-50 border border-slate-250 rounded-xl text-xs text-slate-850 h-24"
                      placeholder="Highlight structural materials, local connectivity, power setups, daylight optimization, ventilation channels, and security provisions..."
                      required
                    />
                  </div>

                  {/* Form Upload components simulation (Requested Images, Documents workflows) */}
                  <div className="grid grid-cols-1 sm:grid-cols-2 gap-4">
                    
                    {/* Media upload */}
                    <div className="p-4 border border-dashed border-slate-300 rounded-xl text-center space-y-2">
                      <Image size={22} className="mx-auto text-indigo-500" />
                      <span className="text-xs font-bold text-slate-700 block">Corporate Photos & Virtual Videos</span>
                      
                      {mediaUploadState === 'uploaded' ? (
                        <div className="text-emerald-600 text-xs font-semibold flex items-center justify-center gap-1">
                          <CheckCircle size={14} />
                          <span>Photos Loaded (vsp_banner.png)</span>
                        </div>
                      ) : (
                        <button
                          type="button"
                          onClick={() => {
                            setMediaUploadState('uploaded');
                            setImagePlaceholder('https://images.unsplash.com/photo-1554469384-e58fac16e23a?auto=format&fit=crop&w=800&q=80');
                          }}
                          className="px-3 py-1 bg-indigo-50 hover:bg-indigo-100 text-indigo-700 text-[10px] font-bold rounded-lg cursor-pointer"
                        >
                          Simulate Media Drag & Drop
                        </button>
                      )}
                    </div>

                    {/* Document upload */}
                    <div className="p-4 border border-dashed border-slate-300 rounded-xl text-center space-y-2">
                      <FileBadge size={22} className="mx-auto text-indigo-500" />
                      <span className="text-xs font-bold text-slate-700 block">Legal Documents & Ownership Proof</span>
                      
                      {docUploadState === 'uploaded' ? (
                        <div className="text-emerald-600 text-xs font-semibold flex items-center justify-center gap-1">
                          <CheckCircle size={14} />
                          <span>Uploaded: {documentName}</span>
                        </div>
                      ) : (
                        <button
                          type="button"
                          onClick={() => {
                            setDocUploadState('uploaded');
                            setDocumentName('VSP_OWNERSHIP_AUDIT_VERIFICATION.pdf');
                          }}
                          className="px-3 py-1 bg-indigo-50 hover:bg-indigo-100 text-indigo-700 text-[10px] font-bold rounded-lg cursor-pointer"
                        >
                          Choose PDF Document
                        </button>
                      )}
                    </div>

                  </div>

                  {/* Amenities checklist */}
                  <div className="space-y-1.5">
                    <label className="text-xs font-bold text-slate-600 block">Asset Amenities Included</label>
                    <div className="grid grid-cols-2 sm:grid-cols-4 gap-2">
                      {AMENITIES_LIST.map((am) => {
                        const hasIt = formAmenities.includes(am);
                        return (
                          <button
                            type="button"
                            key={am}
                            onClick={() => handleToggleFormAmenity(am)}
                            className={`p-1.5 rounded-lg border text-left text-xs transition-all flex items-center justify-between cursor-pointer ${
                              hasIt
                                ? 'bg-indigo-50 border-indigo-250 text-indigo-805 font-semibold'
                                : 'bg-white border-slate-200 text-slate-500'
                            }`}
                          >
                            <span>{am}</span>
                            <span>{hasIt ? '✓' : '•'}</span>
                          </button>
                        );
                      })}
                    </div>
                  </div>

                  {/* Submit button */}
                  <button
                    type="submit"
                    disabled={isPending}
                    className="w-full text-center py-3 bg-indigo-600 hover:bg-indigo-705 text-white font-bold rounded-xl text-xs uppercase tracking-wider cursor-pointer shadow-md"
                  >
                    Submit Listing for Super Admin Verification Approval
                  </button>

                </form>
              )}

            </div>
          )}

          {/* 4. SAVED FAVORITES TAB */}
          {activeTab === 'favorites' && (
            <div className="space-y-4">
              <h3 className="font-sans font-bold text-sm text-slate-800 pb-2 border-b border-slate-100">
                Starred Property Listings
              </h3>

              {favProperties.length === 0 ? (
                <div className="text-center py-10 space-y-3">
                  <span className="text-4xl block">❤️</span>
                  <h4 className="font-semibold text-slate-800 text-sm">No Loved Properties Yet</h4>
                  <p className="text-xs text-slate-500 max-w-sm mx-auto">
                    Click the star/compare icon on any property card to save assets to this quick access board.
                  </p>
                </div>
              ) : (
                <div className="grid grid-cols-1 sm:grid-cols-2 lg:grid-cols-3 gap-4">
                  {favProperties.map((p) => (
                    <div key={p.id} className="bg-slate-50 rounded-2xl border p-4 relative group flex flex-col justify-between hover:shadow-md transition-all">
                      <div>
                        <div className="flex justify-between items-center mb-1">
                          <span className="text-[10px] bg-slate-200 text-slate-700 px-2.5 py-0.5 rounded font-mono font-semibold">
                            {p.subtype}
                          </span>
                          
                          <button
                            onClick={() => onRemoveFavorite(p.id)}
                            className="p-1 hover:bg-rose-50 text-slate-400 hover:text-rose-600 rounded transition-colors cursor-pointer"
                            title="Remove Favorite"
                          >
                            <Trash2 size={12} />
                          </button>
                        </div>

                        <h4 className="font-bold text-slate-800 text-xs line-clamp-1">{p.name}</h4>
                        <p className="text-[11px] text-slate-450 flex items-center gap-1 mt-1">
                          <MapPin size={11} className="text-slate-400 shrink-0" />
                          <span>{p.city}, {p.country}</span>
                        </p>

                        <div className="text-xs font-mono font-bold text-indigo-600 mt-2.5">
                          {p.country === 'USA' ? '$' : '₹'}{p.price.toLocaleString()}
                        </div>
                      </div>

                      <div className="mt-4 pt-3 border-t border-slate-200">
                        <button
                          onClick={() => onViewDetails(p)}
                          className="w-full text-center py-1 bg-indigo-600 hover:bg-indigo-705 text-white rounded text-[10px] font-bold transition-all cursor-pointer"
                        >
                          Check Live Slots & Details
                        </button>
                      </div>

                    </div>
                  ))}
                </div>
              )}
            </div>
          )}

          {/* 5. PAYMENTS & TRANSACTIONS HISTORY TAB */}
          {activeTab === 'transactions' && (
            <div className="space-y-4">
              <h3 className="font-sans font-bold text-sm text-slate-800 pb-2 border-b border-slate-100">
                Payment History & Rent Invoice Ledger
              </h3>

              {myBookings.length === 0 ? (
                <div className="text-center py-10 space-y-3">
                  <span className="text-4xl block">💳</span>
                  <h4 className="font-semibold text-slate-805 text-sm">No Transactions Logged</h4>
                  <p className="text-xs text-slate-500">
                    No payment histories or generated invoice records were detected.
                  </p>
                </div>
              ) : (
                <div className="border border-slate-150 rounded-2xl overflow-hidden">
                  <table className="w-full text-left text-xs border-collapse font-sans">
                    <thead>
                      <tr className="bg-slate-50 text-slate-500 font-bold border-b border-slate-150">
                        <th className="p-3">Receipt ID</th>
                        <th className="p-3">Property Spot</th>
                        <th className="p-3">Logged Date</th>
                        <th className="p-3">Method</th>
                        <th className="p-3">Payment Status</th>
                        <th className="p-3 text-right">Invoice Total</th>
                      </tr>
                    </thead>
                    <tbody>
                      {myBookings.map((b) => (
                        <tr key={b.id} className="border-b last:border-0 hover:bg-slate-50/70 transition-colors">
                          <td className="p-3 font-mono font-semibold text-indigo-700">{b.id}</td>
                          <td className="p-3">
                            <span className="font-medium text-slate-800 line-clamp-1">{b.propertyName}</span>
                          </td>
                          <td className="p-3 font-mono text-slate-500">{b.bookingDate}</td>
                          <td className="p-3 text-slate-600 font-medium">{b.paymentMethod}</td>
                          <td className="p-3">
                            <span className={`px-2 py-0.5 rounded-[4px] text-[9px] font-bold font-mono tracking-wider ${
                              b.paymentStatus === 'paid' ? 'bg-emerald-50 text-emerald-700' : 'bg-amber-50 text-amber-700'
                            }`}>
                              {b.paymentStatus.toUpperCase()}
                            </span>
                          </td>
                          <td className="p-3 text-right font-mono font-bold text-slate-800">
                            {b.paymentMethod === 'Credit Card' ? '$' : '₹'}{b.totalAmount.toLocaleString()}
                          </td>
                        </tr>
                      ))}
                    </tbody>
                  </table>
                </div>
              )}
            </div>
          )}

          {/* 6. SYSTEM SUBSCRIPTION PLANS MATRIX */}
          {activeTab === 'subscriptions' && (
            <div className="space-y-6 animate-fadeIn">
              
              {/* Alert Message for Success */}
              {upgradeMessage && (
                <div id="sub-success-banner" className="p-4 bg-emerald-50 border border-emerald-250 text-emerald-800 rounded-2xl flex items-start gap-3 relative">
                  <div className="bg-emerald-500 text-white rounded-full p-1.5 font-bold h-6 w-6 flex items-center justify-center text-[10px]">✓</div>
                  <div className="flex-1">
                    <h4 className="font-bold text-xs tracking-tight">Membership Upgrade Active!</h4>
                    <p className="text-[11px] text-emerald-700 mt-0.5">{upgradeMessage}</p>
                  </div>
                  <button 
                    onClick={() => setUpgradeMessage('')} 
                    className="absolute top-3 right-3 text-emerald-600 hover:text-emerald-900 font-bold text-xs cursor-pointer"
                  >
                    Dismiss
                  </button>
                </div>
              )}

              {/* Current Membership Header block */}
              <div className="bg-slate-900 border border-slate-800 rounded-3xl p-6 text-white flex flex-col md:flex-row justify-between items-start md:items-center gap-4 relative overflow-hidden shadow-md">
                <div className="absolute right-0 bottom-0 translate-y-12 translate-x-12 h-44 w-44 bg-indigo-500/10 rounded-full blur-3xl pointer-events-none" />
                
                <div className="z-10 space-y-1.5">
                  <span className="text-[9px] uppercase font-bold tracking-widest font-mono text-indigo-405 text-indigo-400 bg-indigo-900/40 border border-indigo-500/20 px-2.5 py-1 rounded-full">
                    Current Active Pass
                  </span>
                  <h3 className="font-sans font-extrabold text-lg tracking-tight flex items-center gap-2">
                    <span>{currentProfile.subscriptionPlan || 'Free'} Plan Workspace</span>
                    <span className="h-2 w-2 rounded-full bg-emerald-400 animate-pulse"></span>
                  </h3>
                  <p className="text-xs text-slate-400">
                    Plan expires: <strong className="text-slate-200 font-mono">{currentProfile.subscriptionExpires || 'Permanent Lifetime Access'}</strong>.
                  </p>
                </div>

                <div className="z-10 bg-slate-800/80 border border-slate-700/50 p-4 rounded-2xl space-y-1 max-w-xs text-xs">
                  <span className="font-bold text-slate-200 block">⭐ Quick Member Benefits</span>
                  <p className="text-[11px] text-slate-400">
                    {currentProfile.subscriptionPlan === 'Corporate VIP' ? (
                      'You have activated premium Corporate high-flyer VIP access. All 20% flat meeting room bookings and prioritized admin lease services are ready.'
                    ) : currentProfile.subscriptionPlan === 'Executive Pass' ? (
                      'You are currently enjoying the Executive Elite Pass benefits, receiving a 10% auto-applied discount and priority service tags.'
                    ) : (
                      'Browse and inquire on unlimited listings. Upgrade below to unlock premium coworking desk reservation discounts and direct compliance proofs.'
                    )}
                  </p>
                </div>
              </div>

              {/* Pricing Plans Selector */}
              <div className="space-y-4">
                <div className="flex flex-col sm:flex-row justify-between items-start sm:items-center gap-3">
                  <div>
                    <h3 className="font-sans font-bold text-sm text-slate-800">
                      Select VSP Membership Tier Matrix
                    </h3>
                    <p className="text-xs text-slate-500 mt-0.5">
                      Upgrading applies instant discount calculations during coworking checkout.
                    </p>
                  </div>

                  {/* Toggle Billing State */}
                  <div className="inline-flex bg-slate-100 p-1.5 rounded-xl border border-slate-200">
                    <button
                      type="button"
                      onClick={() => setBillingCycle('monthly')}
                      className={`px-3 py-1.5 rounded-lg text-xs font-bold transition-all cursor-pointer ${
                        billingCycle === 'monthly'
                          ? 'bg-white text-slate-950 shadow-sm'
                          : 'text-slate-500 hover:text-slate-800'
                      }`}
                    >
                      Monthly Cycle
                    </button>
                    <button
                      type="button"
                      onClick={() => setBillingCycle('yearly')}
                      className={`px-3 py-1.5 rounded-lg text-xs font-bold transition-all cursor-pointer flex items-center gap-1 ${
                        billingCycle === 'yearly'
                          ? 'bg-white text-slate-950 shadow-sm'
                          : 'text-slate-500 hover:text-slate-800'
                      }`}
                    >
                      <span>Annually</span>
                      <span className="text-[8px] bg-indigo-100 text-indigo-700 font-extrabold px-1 rounded">SAVE 20%</span>
                    </button>
                  </div>
                </div>

                {/* Grid Columns */}
                <div className="grid grid-cols-1 md:grid-cols-3 gap-6">
                  
                  {/* Option 1: Free Coworker */}
                  <div className={`p-5 rounded-2xl border bg-white flex flex-col relative justify-between min-h-[350px] ${
                    (currentProfile.subscriptionPlan || 'Free') === 'Free'
                      ? 'border-indigo-500 ring-2 ring-indigo-50'
                      : 'border-slate-200'
                  }`}>
                    {(currentProfile.subscriptionPlan || 'Free') === 'Free' && (
                      <span className="absolute top-3 right-3 text-[9px] bg-indigo-50 border border-indigo-200 text-indigo-750 font-bold px-2 py-0.5 rounded-full uppercase">
                        Current active
                      </span>
                    )}

                    <div className="space-y-4">
                      <div>
                        <span className="text-lg">💻</span>
                        <h4 className="font-sans font-bold text-sm text-slate-955 mt-1">Coworker Basic</h4>
                        <p className="text-xs text-slate-400">Essential browsing and reservation desk resources.</p>
                      </div>

                      <div className="py-2">
                        <span className="text-2xl font-black font-mono text-slate-900">₹0</span>
                        <span className="text-xs text-slate-400 font-medium"> / permanent</span>
                      </div>

                      <ul className="space-y-1.5 text-xs text-slate-600 border-t border-slate-100 pt-3">
                        <li className="flex items-center gap-1.5">
                          <span className="text-emerald-500">✓</span> Standard desk availability bookings
                        </li>
                        <li className="flex items-center gap-1.5">
                          <span className="text-emerald-500">✓</span> Basic physical room inspections
                        </li>
                        <li className="flex items-center gap-1.5">
                          <span className="text-emerald-500">✓</span> Publish 1 digital property listings
                        </li>
                        <li className="text-slate-400 line-through">
                          ✗ Priority verification within 1 hour
                        </li>
                        <li className="text-slate-400 line-through">
                          ✗ Auto-applied 10% workspace discounts
                        </li>
                      </ul>
                    </div>

                    <div className="mt-5 pt-3">
                      <button
                        type="button"
                        disabled
                        className="w-full text-center py-2 border rounded-xl text-xs font-semibold text-slate-405 bg-slate-50 cursor-not-allowed"
                      >
                        {(currentProfile.subscriptionPlan || 'Free') === 'Free' ? 'Current Active' : 'Free Plan'}
                      </button>
                    </div>
                  </div>

                  {/* Option 2: Executive Elite Pass */}
                  <div className={`p-5 rounded-2xl border bg-white flex flex-col relative justify-between min-h-[350px] ${
                    currentProfile.subscriptionPlan === 'Executive Pass'
                      ? 'border-indigo-500 ring-2 ring-indigo-50 shadow-sm'
                      : 'border-slate-200 hover:border-slate-300'
                  }`}>
                    {currentProfile.subscriptionPlan === 'Executive Pass' ? (
                      <span className="absolute top-3 right-3 text-[9px] bg-indigo-50 border border-indigo-200 text-indigo-750 font-bold px-2 py-0.5 rounded-full uppercase">
                        Active Pass
                      </span>
                    ) : (
                      <span className="absolute top-3 right-3 text-[9px] bg-indigo-600 text-white font-bold px-2 py-0.5 rounded-full uppercase">
                        POPULAR
                      </span>
                    )}

                    <div className="space-y-4">
                      <div>
                        <span className="text-lg">⭐</span>
                        <h4 className="font-sans font-bold text-sm text-slate-955 mt-1">Executive Elite Pass</h4>
                        <p className="text-xs text-slate-400">Discount pricing advantages for corporate professionals.</p>
                      </div>

                      <div className="py-2">
                        <span className="text-2xl font-black font-mono text-slate-900">
                          {billingCycle === 'yearly' ? '₹1,999' : '₹2,499'}
                        </span>
                        <span className="text-xs text-slate-400 font-medium">
                          {billingCycle === 'yearly' ? ' / mo (Billed annually)' : ' / month'}
                        </span>
                      </div>

                      <ul className="space-y-1.5 text-xs text-slate-600 border-t border-slate-100 pt-3">
                        <li className="flex items-center gap-1.5 font-semibold text-slate-900">
                          <span className="text-indigo-600 font-bold">10% Off</span> Auto-applied desk entries
                        </li>
                        <li className="flex items-center gap-1.5 font-semibold text-slate-900">
                          <span className="text-indigo-600 font-bold">✓</span> Unlimited custom property listings
                        </li>
                        <li className="flex items-center gap-1.5">
                          <span className="text-emerald-500">✓</span> Rapid verification tags (under 1hr)
                        </li>
                        <li className="flex items-center gap-1.5">
                          <span className="text-emerald-500">✓</span> Executive business lounge logins
                        </li>
                        <li className="flex items-center gap-1.5">
                          <span className="text-emerald-500">✓</span> Free standard legal contract formats
                        </li>
                      </ul>
                    </div>

                    <div className="mt-5 pt-3">
                      <button
                        type="button"
                        onClick={() => {
                          setCheckoutPlan('Executive Pass');
                          setUpgradeMessage('');
                        }}
                        disabled={currentProfile.subscriptionPlan === 'Executive Pass'}
                        className={`w-full text-center py-2 rounded-xl text-xs font-bold transition-all cursor-pointer ${
                          currentProfile.subscriptionPlan === 'Executive Pass'
                            ? 'bg-slate-100 text-slate-400 border cursor-not-allowed'
                            : 'bg-indigo-600 hover:bg-indigo-700 text-white shadow-xs'
                        }`}
                      >
                        {currentProfile.subscriptionPlan === 'Executive Pass' ? 'Active Elite Member' : 'Upgrade to Executive'}
                      </button>
                    </div>
                  </div>

                  {/* Option 3: Corporate VIP */}
                  <div className={`p-5 rounded-2xl border bg-white flex flex-col relative justify-between min-h-[350px] ${
                    currentProfile.subscriptionPlan === 'Corporate VIP'
                      ? 'border-indigo-500 ring-2 ring-indigo-50 shadow-sm'
                      : 'border-slate-200 hover:border-slate-300'
                  }`}>
                    {currentProfile.subscriptionPlan === 'Corporate VIP' ? (
                      <span className="absolute top-3 right-3 text-[9px] bg-indigo-50 border border-indigo-200 text-indigo-750 font-bold px-2 py-0.5 rounded-full uppercase">
                        VIP Active
                      </span>
                    ) : (
                      <span className="absolute top-3 right-3 text-[9px] bg-slate-900 text-amber-400 font-bold px-2 py-0.5 rounded-full uppercase flex items-center gap-0.5">
                        👑 VIP TIER
                      </span>
                    )}

                    <div className="space-y-4">
                      <div>
                        <span className="text-lg">👑</span>
                        <h4 className="font-sans font-bold text-sm text-slate-955 mt-1">Corporate VIP Pass</h4>
                        <p className="text-xs text-slate-400">Priority enterprise support and highest tier discounts.</p>
                      </div>

                      <div className="py-2">
                        <span className="text-2xl font-black font-mono text-slate-900">
                          {billingCycle === 'yearly' ? '₹6,399' : '₹7,999'}
                        </span>
                        <span className="text-xs text-slate-400 font-medium">
                          {billingCycle === 'yearly' ? ' / mo (Billed annually)' : ' / month'}
                        </span>
                      </div>

                      <ul className="space-y-1.5 text-xs text-slate-600 border-t border-slate-100 pt-3">
                        <li className="flex items-center gap-1.5 font-bold text-indigo-900">
                          <span className="text-indigo-600 font-black">20% Off</span> All meeting & conference spaces
                        </li>
                        <li className="flex items-center gap-1.5 font-semibold text-slate-800">
                          <span className="text-emerald-600 font-bold">✓</span> Exclusive Verified Owner-Seller Badge
                        </li>
                        <li className="flex items-center gap-1.5">
                          <span className="text-emerald-500">✓</span> Dedicated phone & business address records
                        </li>
                        <li className="flex items-center gap-1.5">
                          <span className="text-emerald-500">✓</span> On-site physical VIP lounge check-ins
                        </li>
                        <li className="flex items-center gap-1.5 font-semibold text-slate-850">
                          <span className="text-emerald-500">✓</span> VIP corporate lobby signage setups
                        </li>
                      </ul>
                    </div>

                    <div className="mt-5 pt-3">
                      <button
                        type="button"
                        onClick={() => {
                          setCheckoutPlan('Corporate VIP');
                          setUpgradeMessage('');
                        }}
                        disabled={currentProfile.subscriptionPlan === 'Corporate VIP'}
                        className={`w-full text-center py-2 rounded-xl text-xs font-bold transition-all cursor-pointer ${
                          currentProfile.subscriptionPlan === 'Corporate VIP'
                            ? 'bg-slate-100 text-slate-400 border cursor-not-allowed'
                            : 'bg-slate-900 hover:bg-slate-950 text-amber-400 shadow-xs'
                        }`}
                      >
                        {currentProfile.subscriptionPlan === 'Corporate VIP' ? 'Corporate VIP Activated' : 'Go Corporate VIP'}
                      </button>
                    </div>
                  </div>

                </div>
              </div>

              {/* Checkout billing modal simulator overlay details */}
              {checkoutPlan && (
                <div id="subscription-checkout-block" className="mt-6 bg-slate-50 border border-slate-200 rounded-2xl p-6 space-y-6 animate-scaleIn">
                  <div className="flex justify-between items-center pb-2 border-b border-slate-200">
                    <div>
                      <h4 className="font-bold text-xs tracking-tight text-slate-900">
                        VSP Checkout Secure: Upgrading to <span className="text-indigo-650 font-extrabold">{checkoutPlan}</span>
                      </h4>
                      <p className="text-[10px] text-slate-500">Configure simulated billing cycle credentials and payment options.</p>
                    </div>
                    <button
                      onClick={() => setCheckoutPlan(null)}
                      className="text-xs font-bold text-slate-500 hover:text-slate-800 bg-white px-2.5 py-1.5 rounded-lg border hover:bg-slate-50 cursor-pointer"
                    >
                      Cancel
                    </button>
                  </div>

                  <div className="grid grid-cols-1 md:grid-cols-2 gap-6">
                    
                    {/* Invoice mathematical summary */}
                    <div className="space-y-3.5">
                      <span className="text-[10px] uppercase font-bold text-slate-400 font-mono tracking-wider block">Subscription Billing Statement</span>
                      
                      <div className="bg-white rounded-xl border border-slate-200 p-4 space-y-2 text-xs">
                        <div className="flex justify-between">
                          <span className="text-slate-500">Upgrade Option Model:</span>
                          <span className="font-bold text-slate-800">{checkoutPlan}</span>
                        </div>
                        <div className="flex justify-between">
                          <span className="text-slate-500 font-sans">Payment Interval:</span>
                          <span className="font-medium text-slate-850 uppercase">{billingCycle === 'yearly' ? 'Yearly pass (save 20%)' : 'Monthly bill Cycle'}</span>
                        </div>
                        <div className="flex justify-between border-b pb-2">
                          <span className="text-slate-500">Base Plan Price:</span>
                          <span className="font-mono text-slate-800 font-semibold">
                            {billingCycle === 'yearly' 
                              ? checkoutPlan === 'Executive Pass' ? '₹23,988' : '₹76,788'
                              : checkoutPlan === 'Executive Pass' ? '₹2,499' : '₹7,999'
                            }
                          </span>
                        </div>
                        <div className="flex justify-between">
                          <span className="text-slate-500">Tax Breakdown (GST 18%):</span>
                          <span className="font-mono text-slate-655 text-slate-500">
                            {billingCycle === 'yearly'
                              ? checkoutPlan === 'Executive Pass' ? '₹4,317' : '₹13,821'
                              : checkoutPlan === 'Executive Pass' ? '₹449' : '₹1,439'
                            }
                          </span>
                        </div>
                        <div className="flex justify-between pt-2 border-t font-bold text-sm">
                          <span className="text-slate-800">Aggregate Charge (Net):</span>
                          <span className="font-mono text-indigo-700">
                            {billingCycle === 'yearly'
                              ? checkoutPlan === 'Executive Pass' ? '₹28,305' : '₹90,609'
                              : checkoutPlan === 'Executive Pass' ? '₹2,948' : '₹9,438'
                            }
                          </span>
                        </div>
                      </div>

                      <div className="p-3 bg-indigo-50/50 border border-indigo-100 rounded-xl text-[10px] text-indigo-800 font-sans leading-relaxed">
                        💡 <strong>Simulated Corporate Ledger Notes:</strong> No actual charges will be post-drafted. The workspace active credentials will upgrade immediately upon checking the checkout gate below.
                      </div>
                    </div>

                    {/* Payment inputs */}
                    <div className="space-y-4">
                      <span className="text-[10px] uppercase font-bold text-slate-400 font-mono tracking-wider block">Payment Options</span>
                      
                      <div className="grid grid-cols-3 gap-2">
                        {['UPI', 'Credit Card', 'Net Banking'].map((m) => (
                          <button
                            key={m}
                            type="button"
                            onClick={() => setCheckoutPaymentMethod(m as any)}
                            className={`py-2 text-center rounded-xl text-xs font-bold border transition-all cursor-pointer ${
                              checkoutPaymentMethod === m
                                ? 'bg-indigo-600 text-white border-indigo-600'
                                : 'bg-white hover:bg-slate-55 text-slate-600 border-slate-200'
                            }`}
                          >
                            {m === 'UPI' ? '📱 UPI Web' : m === 'Credit Card' ? '💳 Card' : '🏦 Bank Portal'}
                          </button>
                        ))}
                      </div>

                      {/* Payment Inputs */}
                      {checkoutPaymentMethod === 'UPI' && (
                        <div className="space-y-1 animate-fadeIn">
                          <label className="text-[10px] font-bold uppercase text-slate-400 block font-mono">Custom UPI Identifier</label>
                          <input
                            type="text"
                            value={paymentUpiId}
                            onChange={(e) => setPaymentUpiId(e.target.value)}
                            placeholder="e.g. user@ybl, shaik@okhdfc"
                            className="w-full p-2.5 bg-white border border-slate-200 rounded-xl text-xs text-slate-800 focus:outline-none focus:border-indigo-500 font-mono"
                          />
                        </div>
                      )}

                      {checkoutPaymentMethod === 'Credit Card' && (
                        <div className="space-y-3 animate-fadeIn">
                          <div className="space-y-1">
                            <label className="text-[10px] font-bold uppercase text-slate-400 block font-mono">Simulated Card Numbers</label>
                            <input
                              type="text"
                              value={paymentCardNumber}
                              onChange={(e) => setPaymentCardNumber(e.target.value)}
                              placeholder="4111 2222 3333 4444"
                              className="w-full p-2.5 bg-white border border-slate-200 rounded-xl text-xs focus:outline-none focus:border-indigo-505 font-mono"
                            />
                          </div>
                          <div className="grid grid-cols-2 gap-2">
                            <div className="space-y-1">
                              <label className="text-[10px] font-bold uppercase text-slate-400 block font-mono">Expires</label>
                              <input
                                type="text"
                                placeholder="12/28"
                                className="w-full p-2.5 bg-white border border-slate-200 rounded-xl text-xs text-center focus:outline-none font-mono"
                              />
                            </div>
                            <div className="space-y-1">
                              <label className="text-[10px] font-bold uppercase text-slate-400 block font-mono">Security CVV</label>
                              <input
                                type="password"
                                placeholder="***"
                                className="w-full p-2.5 bg-white border border-slate-200 rounded-xl text-xs text-center focus:outline-none font-mono"
                              />
                            </div>
                          </div>
                        </div>
                      )}

                      {checkoutPaymentMethod === 'Net Banking' && (
                        <div className="space-y-1">
                          <label className="text-[10px] font-bold uppercase text-slate-400 block font-mono">Corporate Institutional Banking Gateway</label>
                          <select className="w-full p-2.5 bg-white border border-slate-205 rounded-xl text-xs text-slate-800 focus:outline-none">
                            <option>HDFC Infinite Corporate Netbanking</option>
                            <option>ICICI Commercial Corporate API</option>
                            <option>State Bank of India Corporate portal</option>
                            <option>Chase Business Commerce Hub</option>
                          </select>
                        </div>
                      )}

                      <button
                        type="button"
                        onClick={() => {
                          if (checkoutPaymentMethod === 'Credit Card' && !paymentCardNumber) {
                            alert('Please fill in your simulated Card number.');
                            return;
                          }
                          if (checkoutPaymentMethod === 'UPI' && !paymentUpiId) {
                            alert('Please fill in your mock UPI address.');
                            return;
                          }
                          
                          setSubmittingUpgrade(true);
                          setTimeout(() => {
                            if (onUpdateProfile) {
                              onUpdateProfile({
                                ...currentProfile,
                                subscriptionPlan: checkoutPlan,
                                subscriptionExpires: billingCycle === 'yearly' ? '1 Year renewal cycle' : '1 Month renewal cycle'
                              });
                            }
                            setSubmittingUpgrade(false);
                            setUpgradeMessage(`Successfully upgraded to the high-standard ${checkoutPlan}! All priority features and workspace discount rates are instantly unlocked.`);
                            setCheckoutPlan(null);
                            setPaymentCardNumber('');
                            setPaymentUpiId('');
                          }, 1200);
                        }}
                        disabled={submittingUpgrade}
                        className="w-full text-center py-2.5 rounded-xl text-xs font-bold bg-indigo-600 hover:bg-indigo-705 text-white shadow-md cursor-pointer transition-all disabled:opacity-50"
                      >
                        {submittingUpgrade ? 'Logging secure transaction with VSP ledger...' : 'Pay & Synchronize Membership'}
                      </button>

                    </div>

                  </div>
                </div>
              )}

            </div>
          )}

        </div>
      </div>

      {/* MODAL 1: RESCHEDULE CALENDAR SLOT POPUP */}
      {selectedBookingForAction && (
        <div className="fixed inset-0 bg-slate-900/60 backdrop-blur-subtle z-50 flex items-center justify-center p-4 animate-fadeIn">
          <div className="bg-white rounded-3xl border border-slate-100 shadow-2xl p-6 max-w-md w-full space-y-4">
            
            <div className="flex justify-between items-center pb-2 border-b border-slate-100">
              <h3 className="font-bold text-slate-900 text-sm flex items-center gap-1.5">
                <RefreshCw size={15} className="text-indigo-600 animate-spin" />
                <span>Reschedule Workspace Date / Slot</span>
              </h3>
              <button
                onClick={() => setSelectedBookingForAction(null)}
                className="p-1 hover:bg-slate-100 rounded-full text-slate-400"
              >
                <X size={16} />
              </button>
            </div>

            {rescheduleSuccess ? (
              <div className="text-center py-4 space-y-3">
                <span className="text-3xl block">✓</span>
                <h4 className="font-bold text-slate-900 text-xs sm:text-sm">Modification Logged</h4>
                <p className="text-xs text-slate-500">
                  Rescheduled successfully to <strong className="text-indigo-600">{rescheduleDate}</strong> during <strong>{rescheduleSlot}</strong>.
                </p>
                <button
                  onClick={() => {
                    setSelectedBookingForAction(null);
                    setRescheduleSuccess(false);
                  }}
                  className="px-4 py-2 bg-indigo-600 text-white rounded-xl text-xs font-bold cursor-pointer"
                >
                  Return to Panel
                </button>
              </div>
            ) : (
              <div className="space-y-4">
                <p className="text-xs text-slate-500">
                  Select your new date and target hour slot. Slot checks will validate capacity.
                </p>

                {/* Date select */}
                <div className="space-y-1">
                  <label className="text-[10px] font-bold uppercase text-slate-405 block">Target Date</label>
                  <input
                    type="date"
                    value={rescheduleDate}
                    onChange={(e) => setRescheduleDate(e.target.value)}
                    className="w-full p-2.5 bg-slate-50 border border-slate-200 rounded-xl text-xs focus:outline-none"
                  />
                </div>

                {/* Slot select */}
                <div className="space-y-1">
                  <label className="text-[10px] font-bold uppercase text-slate-405 block">Target Hour Slot</label>
                  <select
                    value={rescheduleSlot}
                    onChange={(e) => setRescheduleSlot(e.target.value)}
                    className="w-full p-2.5 bg-slate-50 border border-slate-200 rounded-xl text-xs focus:outline-none"
                  >
                    <option value="09:00 AM - 10:00 AM">09:00 AM - 10:00 AM (Available)</option>
                    <option value="10:00 AM - 11:00 AM">10:00 AM - 11:00 AM (Available)</option>
                    <option value="11:00 AM - 12:00 PM">11:00 AM - 12:00 PM (Limited)</option>
                    <option value="02:00 PM - 04:00 PM">02:00 PM - 04:00 PM (Available)</option>
                    <option value="Full Day">Full Day Access</option>
                  </select>
                </div>

                <div className="flex gap-2.5 pt-2">
                  <button
                    onClick={() => setSelectedBookingForAction(null)}
                    className="flex-1 py-2 rounded-xl text-xs font-semibold bg-slate-100 hover:bg-slate-200 text-slate-700 cursor-pointer"
                  >
                    Cancel
                  </button>
                  <button
                    onClick={() => {
                      onRescheduleBooking(selectedBookingForAction.id, rescheduleDate, rescheduleSlot);
                      setRescheduleSuccess(true);
                    }}
                    className="flex-1 py-2 rounded-xl text-xs font-semibold bg-indigo-600 hover:bg-indigo-700 text-white cursor-pointer"
                  >
                    Alter Reservation
                  </button>
                </div>
              </div>
            )}

          </div>
        </div>
      )}

      {/* MODAL 2: RENT INVOICE / RECEIPT GENERATOR PDF VIEW */}
      {invoiceForBooking && (
        <div className="fixed inset-0 bg-slate-900/60 backdrop-blur-subtle z-50 flex items-center justify-center p-4 animate-fadeIn">
          <div className="bg-white rounded-3xl border border-slate-100 shadow-2xl p-6 max-w-lg w-full space-y-5">
            
            <div className="flex justify-between items-center pb-2 border-b border-slate-100">
              <div className="flex items-center gap-1.5 text-slate-800">
                <Landmark size={18} className="text-indigo-600 animate-pulse" />
                <span className="font-semibold text-xs sm:text-sm uppercase tracking-wider font-mono">Invoice Entry Receipt</span>
              </div>
              <button
                onClick={() => setInvoiceForBooking(null)}
                className="p-1 hover:bg-slate-100 rounded-full text-slate-400"
              >
                <X size={16} />
              </button>
            </div>

            {/* Generated invoice invoice structure */}
            <div className="bg-slate-50 border p-5 rounded-2xl space-y-4 font-mono text-[10px] text-slate-705 leading-relaxed">
              
              <div className="flex justify-between border-b pb-2">
                <div>
                  <h4 className="font-bold text-xs text-indigo-900 font-sans">VSP COWORKING SPACE LTD</h4>
                  <p className="text-[9px] text-slate-450 font-sans font-medium">Madhapur Corporate Highway Corridor, Hyd, IN</p>
                </div>
                <div className="text-right">
                  <p className="text-[9px] text-slate-500 mb-0.5">INVOICE NO: {invoiceForBooking.id}</p>
                  <span className="text-[8px] bg-slate-200 px-1.5 py-0.5 rounded font-extrabold text-slate-700 uppercase">Paid Receipt</span>
                </div>
              </div>

              <div className="grid grid-cols-2 gap-3 text-[10px]">
                <div>
                  <span className="text-slate-400 block uppercase font-bold text-[8px] tracking-wider">billed to:</span>
                  <span className="font-bold text-slate-800 text-[11px] font-sans">{invoiceForBooking.userName}</span>
                  <p className="text-slate-500">{invoiceForBooking.userEmail}</p>
                </div>
                <div className="text-right">
                  <span className="text-slate-400 block uppercase font-bold text-[8px] tracking-wider">payment reference:</span>
                  <p className="text-slate-650 font-sans font-semibold">Method: {invoiceForBooking.paymentMethod}</p>
                  <p className="text-slate-500">Date: {invoiceForBooking.bookingDate}</p>
                </div>
              </div>

              <div className="border-t border-b py-2 space-y-1.5">
                <div className="flex justify-between items-center text-[10px] font-bold text-slate-800">
                  <span>Description / Asset</span>
                  <span>Total Amount</span>
                </div>
                <div className="flex justify-between items-start text-xs text-slate-600">
                  <div className="max-w-[70%]">
                    <span className="font-bold font-sans text-slate-800 text-[11px] block">{invoiceForBooking.propertyName}</span>
                    <span className="text-[9px] text-slate-400 italic block">{invoiceForBooking.propertyAddress}</span>
                    <span className="text-[9px] text-indigo-700 font-sans">Scheduled Spot Date: {invoiceForBooking.date} ({invoiceForBooking.timeSlot})</span>
                  </div>
                  <span className="font-bold font-mono">
                    {invoiceForBooking.paymentMethod === 'Credit Card' ? '$' : '₹'}{invoiceForBooking.subtotal.toLocaleString()}
                  </span>
                </div>
              </div>

              <div className="space-y-1 text-right text-[10px] bg-white p-2.5 rounded border">
                <div className="flex justify-between text-slate-500">
                  <span>Subtotal:</span>
                  <span>{invoiceForBooking.paymentMethod === 'Credit Card' ? '$' : '₹'}{invoiceForBooking.subtotal.toLocaleString()}</span>
                </div>
                <div className="flex justify-between text-slate-500">
                  <span>Tax & CGST (18% included):</span>
                  <span>{invoiceForBooking.paymentMethod === 'Credit Card' ? '$' : '₹'}{invoiceForBooking.taxes.toLocaleString()}</span>
                </div>
                <hr className="my-1" />
                <div className="flex justify-between font-bold text-slate-800 text-xs">
                  <span>Authorized Net Total:</span>
                  <span className="text-indigo-700">
                    {invoiceForBooking.paymentMethod === 'Credit Card' ? '$' : '₹'}{invoiceForBooking.totalAmount.toLocaleString()}
                  </span>
                </div>
              </div>

              <p className="text-center text-[8px] text-slate-400 pt-1 font-sans">
                Thank you for selecting VSP Coworking Hub network resources. Contact support@vspcowork.com for assistance.
              </p>

            </div>

            {/* Print trigger simulated */}
            <div className="flex gap-2.5">
              <button
                onClick={() => setInvoiceForBooking(null)}
                className="flex-1 py-2 bg-slate-100 hover:bg-slate-205 text-slate-700 rounded-xl text-xs font-semibold cursor-pointer"
              >
                Dismiss View
              </button>
              <button
                onClick={() => alert('Simulating dynamic print / download to local machine files!')}
                className="flex-1 py-2 bg-indigo-600 hover:bg-indigo-700 text-white rounded-xl text-xs font-bold flex items-center justify-center gap-1 cursor-pointer"
              >
                <Download size={13} />
                <span>Simulate Print PDF</span>
              </button>
            </div>

          </div>
        </div>
      )}

    </div>
  );
}
