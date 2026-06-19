import React, { useState } from 'react';
import { Property, RentalDuration, PropertyCategory, UserProfile } from '../types';
import { 
  MapPin, Users, CheckCircle2, Clock, Calendar, ShieldAlert, ArrowLeft, 
  ArrowRight, Phone, Mail, FileText, Send, CheckSquare, MessageSquare, Landmark, HelpCircle 
} from 'lucide-react';

interface PropertyDetailsViewProps {
  property: Property;
  onBackToList: () => void;
  onInitiateBooking: (bookingDetails: {
    duration: RentalDuration | 'one_time_buy';
    date: string;
    timeSlot: string;
    subtotal: number;
    taxes: number;
    totalAmount: number;
    isBuyLead: boolean;
    leadDetails?: {
      message: string;
      category: 'site_visit' | 'pricing' | 'negotiation' | 'general';
      date: string;
    };
  }) => void;
  currentProfile?: UserProfile | null;
}

export default function PropertyDetailsView({ property, onBackToList, onInitiateBooking, currentProfile }: PropertyDetailsViewProps) {
  const [activeImage, setActiveImage] = useState(property.images[0] || property.image);
  
  // Checkout Parameters
  const [selectedDate, setSelectedDate] = useState('2026-06-20');
  const [selectedDuration, setSelectedDuration] = useState<RentalDuration>(
    property.category === 'coworking' ? 'daily' : 'monthly'
  );

  // Time Slot Selection (Available, Booked, Blocked Slots)
  const [selectedSlot, setSelectedSlot] = useState('09:00 AM - 10:00 AM');
  
  // Inquiry fields for Buy Properties
  const [inquiryType, setInquiryType] = useState<'site_visit' | 'pricing' | 'negotiation' | 'general'>('site_visit');
  const [inquiryMessage, setInquiryMessage] = useState('');
  const [submittingInquiry, setSubmittingInquiry] = useState(false);
  const [inquirySuccess, setInquirySuccess] = useState(false);

  // Raw list of example slots specified in prompt
  const slotsConfig = [
    { value: '09:00 AM - 10:00 AM', label: '09:00 AM - 10:00 AM', status: 'Available' },
    { value: '10:00 AM - 11:00 AM', label: '10:00 AM - 11:00 AM', status: 'Available' },
    { value: '11:00 AM - 12:00 PM', label: '11:00 AM - 12:00 PM', status: 'Booked' },
    { value: '12:00 PM - 01:00 PM', label: '12:00 PM - 01:00 PM', status: 'Available' },
    { value: '01:00 PM - 02:00 PM', label: '01:00 PM - 02:00 PM', status: 'Blocked' },
    { value: '02:00 PM - 04:00 PM', label: '02:00 PM - 04:00 PM', status: 'Available' },
    { value: 'Full Day', label: 'Full Day Access', status: 'Available' }
  ];

  // Calendar View Matrix simulation
  const calendarDates = [
    { date: '2026-06-18', label: '18 Jun', status: 'Available' },
    { date: '2026-06-19', label: '19 Jun', status: 'Limited' },
    { date: '2026-06-20', label: '20 Jun', status: 'Available' },
    { date: '2026-06-21', label: '21 Jun', status: 'Blocked' },
    { date: '2026-06-22', label: '22 Jun', status: 'Available' }
  ];

  const isBuyProperty = property.category === 'buy_residential' || property.category === 'buy_commercial';

  // Calculate pricing
  const getSubtotal = () => {
    if (isBuyProperty) {
      return property.price;
    }
    
    // Rent Commercial / Coworking space sliding scaling
    let base = property.price;
    if (selectedDuration === 'hourly') {
      return base / 10;
    } else if (selectedDuration === 'daily') {
      return base;
    } else if (selectedDuration === 'weekly') {
      return base * 5.5;
    } else {
      return base * 22; // Month rate
    }
  };

  const rawSubtotal = Math.round(getSubtotal());
  const isUSD = property.country === 'USA';
  const currencySymbol = isUSD ? '$' : '₹';

  // Apply Active Premium Subscription Discounts
  const plan = currentProfile?.subscriptionPlan || 'Free';
  let discountRate = 0;
  if (plan === 'Executive Pass' && property.category === 'coworking') {
    discountRate = 0.10;
  } else if (plan === 'Corporate VIP' && (property.category === 'coworking' || property.category?.includes('rent'))) {
    discountRate = 0.20;
  }
  const discountAmount = Math.round(rawSubtotal * discountRate);
  const subtotal = rawSubtotal - discountAmount;

  // 18% GST/Tax index
  const taxes = Math.round(subtotal * 0.18);
  const totalAmount = subtotal + taxes;

  const handleProceedBooking = () => {
    onInitiateBooking({
      duration: isBuyProperty ? 'one_time_buy' : selectedDuration,
      date: selectedDate,
      timeSlot: selectedDuration === 'hourly' ? selectedSlot : 'Full Day Duration',
      subtotal,
      taxes,
      totalAmount,
      isBuyLead: false
    });
  };

  const handleInquirySubmit = (e: React.FormEvent) => {
    e.preventDefault();
    setSubmittingInquiry(true);
    
    setTimeout(() => {
      setSubmittingInquiry(false);
      setInquirySuccess(true);
      
      // Let applet know about the inquiry/lead submit by triggering booking completion as a lead
      onInitiateBooking({
        duration: 'one_time_buy',
        date: selectedDate,
        timeSlot: 'Site Visit / Call Request',
        subtotal: property.price,
        taxes: 0,
        totalAmount: property.price,
        isBuyLead: true,
        leadDetails: {
          message: inquiryMessage || 'Requested pricing brochure and site visit details.',
          category: inquiryType,
          date: selectedDate
        }
      });
    }, 1100);
  };

  return (
    <div className="space-y-6">
      
      {/* Back to listings bar */}
      <div>
        <button
          id="back-to-listing-btn"
          onClick={onBackToList}
          className="inline-flex items-center gap-1.5 text-xs font-bold text-slate-500 hover:text-indigo-600 transition-colors uppercase tracking-wider py-1"
        >
          <ArrowLeft size={14} />
          <span>Back to property search spectrum</span>
        </button>
      </div>

      <div className="grid grid-cols-1 lg:grid-cols-12 gap-8">
        
        {/* Left Section: Gallery, Description, Map, Reviews */}
        <div className="lg:col-span-7 space-y-6">
          
          {/* Cover Media Slider */}
          <div className="bg-white rounded-2xl border border-slate-100 overflow-hidden shadow-sm p-3">
            <div className="h-80 md:h-96 rounded-xl overflow-hidden bg-slate-100 relative">
              <img
                src={activeImage}
                alt={property.name}
                className="w-full h-full object-cover transition-opacity duration-300"
                referrerPolicy="no-referrer"
              />
              
              <div className="absolute bottom-4 left-4 bg-slate-905/90 backdrop-blur-md text-white text-[11px] font-bold px-3 py-1 rounded-lg">
                {property.country === 'USA' ? 'Austin & Michigan Portfolio 🇺🇸' : 'Metropolitan Premium Tier 🇮🇳'}
              </div>
            </div>

            {property.images.length > 1 && (
              <div className="flex gap-2.5 mt-3 overflow-x-auto pb-1">
                {property.images.map((img, idx) => (
                  <button
                    id={`gallery-thumb-${idx}`}
                    key={idx}
                    onClick={() => setActiveImage(img)}
                    className={`h-16 w-24 flex-shrink-0 rounded-lg overflow-hidden border-2 transition-all cursor-pointer ${
                      activeImage === img ? 'border-indigo-600 ring-2 ring-indigo-100' : 'border-slate-200'
                    }`}
                  >
                    <img src={img} alt="Thumb" className="w-full h-full object-cover" referrerPolicy="no-referrer" />
                  </button>
                ))}
              </div>
            )}
          </div>

          {/* Description & Specification Card */}
          <div className="bg-white rounded-2xl border border-slate-100 p-6 space-y-4 shadow-sm">
            <div className="flex flex-wrap items-center gap-2">
              <span className="text-[10px] font-extrabold bg-indigo-50 text-indigo-700 px-2.5 py-1 rounded-md uppercase font-mono">
                {property.category.replace('_', ' ')}
              </span>
              <span className="text-[10px] font-extrabold bg-slate-100 text-slate-700 px-2.5 py-1 rounded-md uppercase font-mono">
                {property.subtype}
              </span>
              <span className="text-xs text-slate-400 font-mono">Reference Code: VSP-{property.id}</span>
            </div>

            <h1 className="font-sans font-bold text-xl md:text-2xl text-slate-900 leading-tight">
              {property.name}
            </h1>

            <div className="flex items-center gap-1.5 text-slate-600 text-sm">
              <MapPin size={15} className="text-indigo-500 shrink-0" />
              <span className="font-medium">{property.address}, {property.area ? `${property.area}, ` : ''}{property.city}, {property.state}</span>
            </div>

            <p className="text-sm text-slate-600 leading-relaxed font-sans pt-2">
              {property.description}
            </p>
          </div>

          {/* Amenities & Deliverables */}
          <div className="bg-white rounded-2xl border border-slate-100 p-6 space-y-3 shadow-sm">
            <h3 className="font-sans font-bold text-sm text-slate-900 pb-2 border-b border-slate-100">
              VSP Certified Property Facilities
            </h3>
            <div className="grid grid-cols-2 sm:grid-cols-3 gap-3 pt-2">
              {property.amenities.map((amenity, i) => (
                <div key={i} className="flex items-center gap-2 text-xs text-slate-600 bg-slate-50 p-2.5 rounded-xl border border-slate-100/50">
                  <CheckSquare size={14} className="text-emerald-500 shrink-0" />
                  <span className="font-medium">{amenity}</span>
                </div>
              ))}
            </div>
          </div>

          {/* Client Relationship & Support Manager */}
          <div className="bg-white rounded-2xl border border-slate-100 p-6 space-y-4 shadow-sm">
            <div className="flex items-center justify-between pb-2 border-b border-slate-100">
              <h3 className="font-sans font-bold text-sm text-slate-900">
                Direct Listing Owner / Advisor
              </h3>
              <span className="inline-flex h-2.5 w-2.5 rounded-full bg-emerald-500 animate-ping" title="Agent Online"></span>
            </div>

            <div className="flex flex-col sm:flex-row gap-4 justify-between items-start sm:items-center">
              <div className="flex items-center gap-3">
                <div className="h-12 w-12 rounded-full bg-gradient-to-tr from-indigo-505 to-indigo-600 text-white flex items-center justify-center font-bold text-base border">
                  {property.ownerName.charAt(0)}
                </div>
                <div>
                  <h4 className="font-bold text-slate-800 text-xs sm:text-sm">{property.ownerName}</h4>
                  <p className="text-[11px] text-indigo-600 font-mono font-medium">{property.ownerEmail}</p>
                </div>
              </div>

              <div className="flex gap-2 w-full sm:w-auto">
                <a
                  href={`tel:${property.ownerPhone}`}
                  className="flex-1 sm:flex-initial flex items-center justify-center gap-1.5 px-3.5 py-2 rounded-xl border border-slate-200 hover:border-slate-300 text-xs text-slate-700 bg-white hover:bg-slate-50 font-semibold transition-all"
                >
                  <Phone size={13} className="text-indigo-600" />
                  <span>Call Adv</span>
                </a>
                <a
                  href={`mailto:${property.ownerEmail}`}
                  className="flex-1 sm:flex-initial flex items-center justify-center gap-1.5 px-3.5 py-2 rounded-xl border border-slate-200 hover:border-slate-300 text-xs text-slate-700 bg-white hover:bg-slate-50 font-semibold transition-all"
                >
                  <Mail size={13} className="text-indigo-600" />
                  <span>Email Owner</span>
                </a>
              </div>
            </div>
          </div>

        </div>

        {/* Right Section: Core Checkout Scheduling Form */}
        <div className="lg:col-span-5">
          <div className="sticky top-6 space-y-6">
            
            {isBuyProperty ? (
              // PURCHASE INQUIRY / SITE VISIT FORM
              <div className="bg-white rounded-2xl border border-slate-100 shadow-xl p-6 space-y-5">
                <div className="border-b border-slate-150 pb-3">
                  <span className="text-[10px] font-extrabold uppercase tracking-wider text-emerald-600 bg-emerald-50 px-2.5 py-0.5 rounded-md">
                    Direct Sales Offer
                  </span>
                  <h2 className="font-sans font-bold text-base text-slate-900 mt-2">
                    Inquire & Schedule Site Visit
                  </h2>
                </div>

                {inquirySuccess ? (
                  <div className="text-center py-4 space-y-3 animate-fadeIn">
                    <div className="inline-flex h-12 w-12 rounded-full bg-emerald-50 text-emerald-600 items-center justify-center text-xl font-bold">
                      ✓
                    </div>
                    <h3 className="font-bold text-slate-800 text-sm">Inquiry Lead Logged Successfully</h3>
                    <p className="text-xs text-slate-500">
                      Our relationship architect will call you on your registered cell number to arrange the site inspection.
                    </p>
                    <button
                      onClick={() => setInquirySuccess(false)}
                      className="px-4 py-2 bg-slate-100 hover:bg-slate-200 text-slate-700 text-xs font-semibold rounded-lg"
                    >
                      Submit Another Query
                    </button>
                  </div>
                ) : (
                  <form onSubmit={handleInquirySubmit} className="space-y-4">
                    
                    {/* Choose Date */}
                    <div className="space-y-1.5">
                      <label className="text-xs font-bold text-slate-600 block">
                        Preferred Date of Site Visit
                      </label>
                      <div className="relative">
                        <Calendar size={13} className="absolute left-3.5 top-3.5 text-slate-400" />
                        <input
                          type="date"
                          value={selectedDate}
                          onChange={(e) => setSelectedDate(e.target.value)}
                          className="w-full pl-9 pr-3 py-2 bg-slate-50 border border-slate-200 rounded-xl text-xs text-slate-800 focus:outline-none focus:bg-white"
                          required
                        />
                      </div>
                    </div>

                    {/* Inquiry Type */}
                    <div className="space-y-1.5">
                      <label className="text-xs font-bold text-slate-600 block">
                        Nature of Inquiry
                      </label>
                      <div className="grid grid-cols-2 gap-2">
                        {[
                          { key: 'site_visit', label: 'Site Inspection' },
                          { key: 'pricing', label: 'Brochure / Pricing' },
                          { key: 'negotiation', label: 'Bid Negotiation' },
                          { key: 'general', label: 'General Info' }
                        ].map((opt) => (
                          <button
                            key={opt.key}
                            type="button"
                            onClick={() => setInquiryType(opt.key as any)}
                            className={`px-3 py-2 border rounded-xl text-xs text-center font-medium cursor-pointer transition-all ${
                              inquiryType === opt.key
                                ? 'bg-indigo-600 text-white border-indigo-600 shadow-sm'
                                : 'bg-slate-50 hover:bg-slate-100 text-slate-700 border-slate-200'
                            }`}
                          >
                            {opt.label}
                          </button>
                        ))}
                      </div>
                    </div>

                    {/* Message Box */}
                    <div className="space-y-1.5">
                      <label className="text-xs font-bold text-slate-600 block">
                        Additional Message for Seller
                      </label>
                      <textarea
                        value={inquiryMessage}
                        onChange={(e) => setInquiryMessage(e.target.value)}
                        placeholder="Say something about your business needs or timing suitability..."
                        className="w-full p-3 bg-slate-50 border border-slate-200 rounded-xl text-xs text-slate-800 focus:outline-none focus:bg-white h-20 resize-none"
                      />
                    </div>

                    {/* Financial Estimator Preview */}
                    <div className="bg-slate-50 rounded-xl p-3 border border-slate-150 space-y-1">
                      <div className="flex justify-between text-[11px] text-slate-500">
                        <span>Lump-sum Quote:</span>
                        <span className="font-bold text-slate-800 font-mono">
                          {currencySymbol}{property.price.toLocaleString()}
                        </span>
                      </div>
                      <div className="flex justify-between text-[11px] text-slate-500">
                        <span>Registration taxes:</span>
                        <span className="text-indigo-600">Included on request</span>
                      </div>
                    </div>

                    {/* Send CTA */}
                    <button
                      type="submit"
                      disabled={submittingInquiry}
                      className="w-full flex items-center justify-center gap-1.5 bg-indigo-600 hover:bg-indigo-700 disabled:opacity-50 text-white font-bold py-2.5 rounded-xl text-xs transition-transform active:scale-95 cursor-pointer shadow-sm"
                    >
                      {submittingInquiry ? (
                        <span>Logging Lead Details...</span>
                      ) : (
                        <>
                          <Send size={13} />
                          <span>Submit Official Inquiry Interest</span>
                        </>
                      )}
                    </button>

                  </form>
                )}

              </div>
            ) : (
              // RENTAL & COWORKING RESERVATION SLOT WIDGET
              <div className="bg-white rounded-2xl border border-slate-100 shadow-xl p-6 space-y-5">
                
                <div className="border-b border-slate-150 pb-3">
                  <span className="text-[10px] font-extrabold uppercase tracking-wider text-indigo-600 bg-indigo-50 px-2.5 py-0.5 rounded-md">
                    Instant Scheduling Engine
                  </span>
                  <h2 className="font-sans font-bold text-base text-slate-900 mt-2">
                    Book Workspace Slot
                  </h2>
                </div>

                {/* Calendar View Selector */}
                <div className="space-y-2">
                  <div className="flex justify-between items-center text-xs font-bold text-slate-600">
                    <span>1. Choice Date Calendar</span>
                    <span className="text-indigo-600 font-mono font-medium">{selectedDate}</span>
                  </div>
                  
                  <div className="grid grid-cols-5 gap-1">
                    {calendarDates.map((item) => {
                      const isSelected = selectedDate === item.date;
                      const isBlocked = item.status === 'Blocked';
                      return (
                        <button
                          key={item.date}
                          disabled={isBlocked}
                          onClick={() => setSelectedDate(item.date)}
                          className={`flex flex-col items-center p-1.5 border rounded-xl transition-all cursor-pointer ${
                            isSelected
                              ? 'bg-indigo-600 border-indigo-600 text-white shadow-md'
                              : isBlocked
                                ? 'bg-slate-100 border-slate-200 text-slate-300 cursor-not-allowed opacity-40'
                                : 'bg-slate-50 hover:bg-slate-100 text-slate-700 border-slate-200'
                          }`}
                        >
                          <span className="text-[10px] font-bold">{item.label}</span>
                          <span className={`text-[8px] mt-0.5 ${isSelected ? 'text-indigo-100' : 'text-slate-400 font-medium'}`}>
                            {item.status === 'Blocked' ? 'Blocked' : 'Slots'}
                          </span>
                        </button>
                      );
                    })}
                  </div>
                </div>

                {/* Rental Duration Types Choice */}
                <div className="space-y-2">
                  <span className="text-xs font-bold text-slate-600 block">
                    2. Select Rental Cycle
                  </span>
                  <div className="grid grid-cols-4 gap-1.5">
                    {[
                      { key: 'hourly', label: 'Hourly' },
                      { key: 'daily', label: 'Daily' },
                      { key: 'weekly', label: 'Weekly' },
                      { key: 'monthly', label: 'Monthly' }
                    ].map((tier) => (
                      <button
                        key={tier.key}
                        onClick={() => setSelectedDuration(tier.key as RentalDuration)}
                        className={`py-2 px-1.5 rounded-xl border text-center text-xs font-bold cursor-pointer transition-all ${
                          selectedDuration === tier.key
                            ? 'bg-slate-900 text-white border-slate-905 shadow-sm font-semibold'
                            : 'bg-white hover:bg-slate-50 border-slate-200 text-slate-600'
                        }`}
                      >
                        {tier.label}
                      </button>
                    ))}
                  </div>
                </div>

                {/* Real-time Hourly Available, Booked, Blocked slots selector */}
                {selectedDuration === 'hourly' && (
                  <div className="space-y-2">
                    <span className="text-xs font-bold text-slate-600 block">
                      3. Hour Slots Management Panel
                    </span>
                    
                    <div className="grid grid-cols-2 gap-1.5 max-h-40 overflow-y-auto pr-1">
                      {slotsConfig.map((item) => {
                        const isSelected = selectedSlot === item.value;
                        const isBooked = item.status === 'Booked';
                        const isBlocked = item.status === 'Blocked';
                        
                        return (
                          <button
                            key={item.value}
                            type="button"
                            disabled={isBooked || isBlocked}
                            onClick={() => setSelectedSlot(item.value)}
                            className={`p-2 rounded-xl border text-left text-xs transition-all flex items-center justify-between ${
                              isSelected
                                ? 'bg-indigo-50 border-indigo-400 text-indigo-700 font-bold'
                                : isBooked || isBlocked
                                  ? 'bg-slate-100 text-slate-400 border-slate-200 cursor-not-allowed opacity-50'
                                  : 'bg-slate-50 hover:bg-slate-100 text-slate-705 border-slate-200'
                            }`}
                          >
                            <span className="truncate">{item.label}</span>
                            <span className={`h-1.5 w-1.5 rounded-full shrink-0 ml-1 ${
                              isBooked ? 'bg-rose-500' : isBlocked ? 'bg-amber-500' : 'bg-emerald-500 animate-pulse'
                            }`} title={item.status} />
                          </button>
                        );
                      })}
                    </div>
                  </div>
                )}

                {/* Financial invoice Estimator */}
                <div className="bg-slate-55 border border-slate-150 rounded-2xl p-4 space-y-2.5">
                  <span className="text-[9px] font-extrabold text-slate-450 uppercase tracking-widest block font-sans">
                    Invoice Summary Detail
                  </span>
                  
                  <div className="space-y-1.5 text-xs">
                    <div className="flex justify-between text-slate-500">
                      <span>Rate base option ({selectedDuration.toUpperCase()})</span>
                      <span className="font-semibold text-slate-900 font-mono">{currencySymbol}{rawSubtotal.toLocaleString()}</span>
                    </div>

                    {discountAmount > 0 && (
                      <div className="flex justify-between text-emerald-700 font-semibold bg-emerald-50 px-2 py-1.5 rounded-lg border border-emerald-200">
                        <span className="flex items-center gap-1 text-[11px]">
                          <span>⭐</span>
                          <span>{plan} ({discountRate * 100}% Discount)</span>
                        </span>
                        <span className="font-mono">-{currencySymbol}{discountAmount.toLocaleString()}</span>
                      </div>
                    )}

                    <div className="flex justify-between text-slate-500">
                      <span>Standard GST / taxes (18% calculated)</span>
                      <span className="font-semibold text-slate-900 font-mono">{currencySymbol}{taxes.toLocaleString()}</span>
                    </div>

                    <hr className="border-slate-150" />

                    <div className="flex justify-between text-sm font-bold pt-0.5">
                      <span className="text-slate-800">Total Net Cost</span>
                      <span className="text-indigo-700 font-sans text-base">
                        {currencySymbol}{totalAmount.toLocaleString()}
                      </span>
                    </div>
                  </div>
                </div>

                {/* Book Spot Trigger */}
                <button
                  id="proceed-to-book-btn"
                  onClick={handleProceedBooking}
                  className="w-full flex items-center justify-center gap-1 bg-indigo-600 hover:bg-indigo-700 text-white font-bold py-3 rounded-xl text-xs transition-transform active:scale-95 cursor-pointer shadow-md shadow-indigo-100"
                >
                  <span>Lock Slot & Proceed to Pay</span>
                  <ArrowRight size={13} />
                </button>

                <div className="flex items-start gap-1.5 text-[10px] text-slate-400 bg-blue-50/20 p-2.5 rounded-lg border border-blue-105">
                  <ShieldAlert size={14} className="text-blue-500 shrink-0 mt-0.5" />
                  <span>Instant reschedule or full Cancellation refunds up to 24 hours prior allowed under VSP assurance policy.</span>
                </div>

              </div>
            )}

          </div>
        </div>

      </div>

    </div>
  );
}
