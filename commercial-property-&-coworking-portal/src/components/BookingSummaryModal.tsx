import React, { useState } from 'react';
import { Property, RentalDuration } from '../types';
import { CreditCard, Smartphone, ShieldCheck, Landmark, Check, AlertCircle, X, ArrowLeft } from 'lucide-react';

interface BookingSummaryModalProps {
  property: Property;
  bookingConfig: {
    duration: RentalDuration;
    date: string;
    timeSlot: string;
    subtotal: number;
    taxes: number;
    totalAmount: number;
  };
  onClose: () => void;
  onPaymentSuccess: (method: 'UPI' | 'Credit Card' | 'Debit Card' | 'Net Banking') => void;
}

export default function BookingSummaryModal({
  property,
  bookingConfig,
  onClose,
  onPaymentSuccess
}: BookingSummaryModalProps) {
  const [selectedMethod, setSelectedMethod] = useState<'UPI' | 'Credit Card' | 'Debit Card' | 'Net Banking'>('UPI');
  
  // Card Form Simulator
  const [cardNumber, setCardNumber] = useState('');
  const [cardHolder, setCardHolder] = useState('');
  const [cardExpiry, setCardExpiry] = useState('');
  const [cardCvv, setCardCvv] = useState('');
  const [cardError, setCardError] = useState('');

  // Net banking simulator
  const [selectedBank, setSelectedBank] = useState('HDFC Bank');

  const handleCardSubmit = (e: React.FormEvent) => {
    e.preventDefault();
    if (cardNumber.length < 16) {
      setCardError('Please enter a valid 16-digit card number.');
      return;
    }
    if (!cardExpiry.includes('/')) {
      setCardError('Expiry must be in MM/YY format.');
      return;
    }
    if (cardCvv.length < 3) {
      setCardError('Invalid security CVV code.');
      return;
    }
    setCardError('');
    onPaymentSuccess(selectedMethod);
  };

  return (
    <div id="booking-summary-root" className="fixed inset-0 z-50 bg-slate-900/60 backdrop-blur-xs flex items-center justify-center p-4">
      <div 
        className="bg-white rounded-2xl border border-slate-100 shadow-xl max-w-4xl w-full flex flex-col md:flex-row overflow-hidden animate-scaleUp max-h-[90vh] md:max-h-none overflow-y-auto"
      >
        {/* Left pane: Step 9 Booking Summary */}
        <div className="p-6 md:p-8 bg-slate-50 md:border-r border-slate-100 md:w-5/12 flex flex-col justify-between space-y-6">
          <div className="space-y-4">
            <div className="flex justify-between items-center pb-2 border-b border-slate-200">
              <span className="text-xs font-bold uppercase tracking-wider text-slate-500">
                Step 9: Booking Summary
              </span>
              <button 
                id="close-summary-btn"
                onClick={onClose} 
                className="text-slate-400 hover:text-slate-600 transition-colors"
              >
                <X size={18} />
              </button>
            </div>

            {/* Micro layout of property */}
            <div className="flex gap-3 items-center">
              <img
                src={property.image}
                alt={property.name}
                className="h-14 w-14 rounded-lg object-cover"
                referrerPolicy="no-referrer"
              />
              <div>
                <h4 className="font-sans font-semibold text-slate-800 text-xs line-clamp-1">{property.name}</h4>
                <p className="text-[10px] text-slate-400 line-clamp-1">{property.address}</p>
              </div>
            </div>

            <hr className="border-slate-200" />

            {/* Selected Booking Parameters */}
            <div className="space-y-3.5 text-xs text-slate-700">
              <div className="flex justify-between">
                <span className="text-slate-500">Reservation Date</span>
                <span className="font-semibold">{bookingConfig.date}</span>
              </div>
              <div className="flex justify-between">
                <span className="text-slate-500">Chosen Duration</span>
                <span className="font-semibold capitalize">{bookingConfig.duration}</span>
              </div>
              <div className="flex justify-between">
                <span className="text-slate-500">Time / Period</span>
                <span className="font-semibold text-right max-w-[140px] truncate">{bookingConfig.timeSlot}</span>
              </div>
            </div>

            <hr className="border-slate-200" />

            {/* Invoice Breakdown */}
            <div className="space-y-2 text-xs">
              <div className="flex justify-between text-slate-600">
                <span>Space Subtotal</span>
                <span className="font-mono font-semibold">
                  {property.country === 'USA' ? '$' : '₹'}{bookingConfig.subtotal.toLocaleString()}
                </span>
              </div>
              
              <div className="flex justify-between text-slate-600">
                <span>Integrated GST (18%)</span>
                <span className="font-mono font-semibold">
                  {property.country === 'USA' ? '$' : '₹'}{bookingConfig.taxes.toLocaleString()}
                </span>
              </div>

              <div className="flex justify-between text-sm pt-2 border-t border-slate-200 font-bold text-slate-800">
                <span>Total Payable Amount</span>
                <span className="text-indigo-650 font-mono font-bold text-base">
                  {property.country === 'USA' ? '$' : '₹'}{bookingConfig.totalAmount.toLocaleString()}
                </span>
              </div>
            </div>
          </div>

          <div className="flex items-center gap-1.5 text-[10px] text-slate-400 font-mono">
            <ShieldCheck size={14} className="text-indigo-500" />
            <span>Secure ISO 27001 Gateway</span>
          </div>
        </div>

        {/* Right pane: Step 10 Payment simulator */}
        <div className="p-6 md:p-8 flex-1 flex flex-col justify-between space-y-6">
          <div>
            <span className="text-xs font-bold uppercase tracking-wider text-slate-400 block mb-4">
              Step 10: Select Secure Payment Method
            </span>

            {/* Main Tabs for custom methods */}
            <div className="grid grid-cols-4 gap-2 mb-6">
              {[
                { id: 'UPI', label: 'UPI / Scan', icon: Smartphone },
                { id: 'Credit Card', label: 'Credit Card', icon: CreditCard },
                { id: 'Debit Card', label: 'Debit Card', icon: CreditCard },
                { id: 'Net Banking', label: 'Net Banking', icon: Landmark }
              ].map((tab) => {
                const IconComp = tab.icon;
                const isSelected = selectedMethod === tab.id;
                return (
                  <button
                    id={`pay-tab-${tab.id.toLowerCase().replace(/\s+/g, '-')}`}
                    key={tab.id}
                    onClick={() => {
                      setSelectedMethod(tab.id as any);
                      setCardError('');
                    }}
                    className={`flex flex-col items-center justify-center p-2.5 rounded-xl border text-center transition-all cursor-pointer ${
                      isSelected
                        ? 'bg-indigo-50/80 border-indigo-600 font-semibold text-indigo-700'
                        : 'bg-white hover:bg-slate-50 text-slate-600 border-slate-200'
                    }`}
                  >
                    <IconComp size={16} className={isSelected ? 'text-indigo-600' : 'text-slate-400'} />
                    <span className="text-[10px] mt-1.5">{tab.label}</span>
                  </button>
                );
              })}
            </div>

            {/* TAB PANES */}
            
            {/* 1. UPI Tab Content */}
            {selectedMethod === 'UPI' && (
              <div className="space-y-4 text-center">
                <div className="bg-slate-50 rounded-xl p-4 border border-dashed border-slate-300 max-w-xs mx-auto space-y-3">
                  <span className="text-xs font-bold text-slate-600">Scan BHIM UPI QR Code</span>
                  
                  {/* Generated simulated fine-art custom SVG QR code */}
                  <div className="bg-white p-3.5 rounded-lg border inline-block select-none shadow-xs">
                    <svg className="w-28 h-28" viewBox="0 0 100 100">
                      {/* Corner squares (QR Finder patterns) */}
                      <rect x="0" y="0" width="30" height="30" fill="#4f46e5" />
                      <rect x="5" y="5" width="20" height="20" fill="white" />
                      <rect x="10" y="10" width="10" height="10" fill="#4f46e5" />

                      <rect x="70" y="0" width="30" height="30" fill="#4f46e5" />
                      <rect x="75" y="5" width="20" height="20" fill="white" />
                      <rect x="80" y="10" width="10" height="10" fill="#4f46e5" />

                      <rect x="0" y="70" width="30" height="30" fill="#4f46e5" />
                      <rect x="5" y="75" width="20" height="20" fill="white" />
                      <rect x="10" y="80" width="10" height="10" fill="#4f46e5" />

                      {/* Random mock QR pixels */}
                      <rect x="40" y="10" width="10" height="10" fill="#1e293b" />
                      <rect x="50" y="20" width="10" height="10" fill="#1e293b" />
                      <rect x="40" y="40" width="20" height="20" fill="#4f46e5" />
                      <rect x="80" y="40" width="10" height="10" fill="#1e293b" />
                      <rect x="40" y="80" width="10" height="10" fill="#1e293b" />
                      <rect x="80" y="80" width="10" height="10" fill="#1e293b" />
                      <rect x="55" y="70" width="10" height="10" fill="#1e293b" />
                      <rect x="70" y="55" width="10" height="10" fill="#1e293b" />
                    </svg>
                  </div>

                  <p className="text-[10px] text-slate-500 font-mono">
                    Official VPA ID: <span className="font-bold underline">cospace@okhdfc</span>
                  </p>
                </div>

                <div className="space-y-2">
                  <button
                    id="submit-upi-btn"
                    onClick={() => onPaymentSuccess('UPI')}
                    className="w-full flex items-center justify-center gap-1.5 bg-indigo-600 hover:bg-indigo-700 text-white font-semibold py-2.5 px-4 rounded-xl text-xs transition-all shadow-xs cursor-pointer"
                  >
                    <Check size={14} />
                    <span>Confirm & Simulate BHIM UPI Payment</span>
                  </button>
                  <p className="text-[10px] text-slate-400">Clicking above mimics receiving instant call-back validation check.</p>
                </div>
              </div>
            )}

            {/* 2. Credit / Debit Card Tab Content */}
            {(selectedMethod === 'Credit Card' || selectedMethod === 'Debit Card') && (
              <form onSubmit={handleCardSubmit} className="space-y-4">
                <div className="space-y-3 bg-slate-50 p-4 rounded-xl border">
                  <div>
                    <label className="block text-[10px] font-semibold text-slate-500 uppercase mb-1">Holder Name</label>
                    <input
                      id="card-holder-input"
                      type="text"
                      value={cardHolder}
                      onChange={(e) => setCardHolder(e.target.value)}
                      placeholder="E.g. Kunal Shah"
                      required
                      className="w-full bg-white border border-slate-200 rounded-lg px-3 py-1.5 text-xs text-slate-800 focus:outline-none focus:border-indigo-500"
                    />
                  </div>

                  <div>
                    <label className="block text-[10px] font-semibold text-slate-500 uppercase mb-1">16-Digit Card Number</label>
                    <input
                      id="card-number-input"
                      type="text"
                      maxLength={16}
                      value={cardNumber}
                      onChange={(e) => setCardNumber(e.target.value.replace(/\D/g, ''))}
                      placeholder="4321 8820 9921 1002"
                      required
                      className="w-full bg-white border border-slate-200 rounded-lg px-3 py-1.5 text-xs text-slate-800 font-mono focus:outline-none focus:border-indigo-500"
                    />
                  </div>

                  <div className="grid grid-cols-2 gap-3">
                    <div>
                      <label className="block text-[10px] font-semibold text-slate-500 uppercase mb-1">Expiry Date</label>
                      <input
                        id="card-expiry-input"
                        type="text"
                        maxLength={5}
                        placeholder="MM/YY"
                        value={cardExpiry}
                        onChange={(e) => setCardExpiry(e.target.value)}
                        required
                        className="w-full bg-white border border-slate-200 rounded-lg px-3 py-1.5 text-xs text-slate-800 font-mono focus:outline-none focus:border-indigo-500 text-center"
                      />
                    </div>
                    <div>
                      <label className="block text-[10px] font-semibold text-slate-500 uppercase mb-1">CVV PIN</label>
                      <input
                        id="card-cvv-input"
                        type="password"
                        maxLength={3}
                        placeholder="•••"
                        value={cardCvv}
                        onChange={(e) => setCardCvv(e.target.value.replace(/\D/g, ''))}
                        required
                        className="w-full bg-white border border-slate-200 rounded-lg px-3 py-1.5 text-xs text-slate-800 font-mono focus:outline-none focus:border-indigo-500 text-center"
                      />
                    </div>
                  </div>
                </div>

                {cardError && (
                  <div className="flex items-center gap-1.5 text-[11px] text-rose-600 bg-rose-50 p-2.5 rounded-lg">
                    <AlertCircle size={13} />
                    <span>{cardError}</span>
                  </div>
                )}

                <button
                  id="submit-card-btn"
                  type="submit"
                  className="w-full flex items-center justify-center gap-1.5 bg-indigo-600 hover:bg-indigo-700 text-white font-semibold py-2.5 px-4 rounded-xl text-xs transition-all shadow-xs cursor-pointer"
                >
                  <Check size={14} />
                  <span>Secure Pay {property.country === 'USA' ? '$' : '₹'}{bookingConfig.totalAmount.toLocaleString()}</span>
                </button>
              </form>
            )}

            {/* 3. Net Banking Tab Content */}
            {selectedMethod === 'Net Banking' && (
              <div className="space-y-4 text-center">
                <div className="space-y-2 bg-slate-50 p-4 rounded-xl border text-left">
                  <span className="text-[10px] text-slate-400 uppercase tracking-wider block font-bold mb-1">Choose Authorized institution</span>
                  <div className="grid grid-cols-2 gap-2">
                    {['HDFC Bank', 'ICICI Bank', 'State Bank of India', 'Axis Bank', 'Kotak Mahindra', 'Yes Bank'].map((bank) => (
                      <button
                        id={`bank-select-${bank.toLowerCase().replace(/\s+/g, '-')}`}
                        key={bank}
                        type="button"
                        onClick={() => setSelectedBank(bank)}
                        className={`text-slate-700 border rounded-lg px-3 py-2 text-xs font-medium text-left transition-all cursor-pointer ${
                          selectedBank === bank
                            ? 'bg-indigo-50 border-indigo-500 text-indigo-800 font-semibold'
                            : 'bg-white border-slate-250 hover:bg-slate-50'
                        }`}
                      >
                        {bank}
                      </button>
                    ))}
                  </div>
                </div>

                <button
                  id="submit-nb-btn"
                  onClick={() => onPaymentSuccess('Net Banking')}
                  className="w-full flex items-center justify-center gap-1.5 bg-indigo-600 hover:bg-indigo-700 text-white font-semibold py-2.5 px-4 rounded-xl text-xs transition-all shadow-xs cursor-pointer"
                >
                  <Check size={14} />
                  <span>Redirect to {selectedBank} Portal</span>
                </button>
              </div>
            )}
          </div>

          <div className="flex items-center justify-center gap-1 text-[11px] text-slate-400">
            <span>By scheduling, you agree to our corporate lease terms.</span>
          </div>
        </div>
      </div>
    </div>
  );
}
