import React from 'react';
import { Booking, Property } from '../types';
import { CheckCircle2, FileText, Download, Printer, ArrowRight, Share2, Calendar, Clock, MapPin, Users } from 'lucide-react';

interface BookingConfirmationProps {
  booking: Booking;
  property: Property;
  onGoToMyBookings: () => void;
}

export default function BookingConfirmationScreen({
  booking,
  property,
  onGoToMyBookings
}: BookingConfirmationProps) {

  // Simple print command
  const handlePrint = () => {
    window.print();
  };

  return (
    <div className="max-w-3xl mx-auto space-y-6">
      {/* Step 11 Glow Success */}
      <div className="bg-emerald-50 border border-emerald-100 rounded-2xl p-6 text-center space-y-3">
        <div className="h-14 w-14 bg-emerald-500 text-white rounded-full flex items-center justify-center mx-auto shadow-md">
          <CheckCircle2 size={32} />
        </div>
        <h2 className="font-sans font-bold text-xl text-emerald-900">Step 11: Booking confirmed successfully!</h2>
        <p className="text-xs text-emerald-700 max-w-md mx-auto">
          Your lease contract has been generated. Property owner <span className="font-semibold">{property.ownerName}</span> has been updated.
        </p>
        <div className="font-mono text-xs font-bold bg-white border border-emerald-200 text-slate-700 px-3 py-1 rounded inline-block">
          Booking ID: {booking.id}
        </div>
      </div>

      {/* Main Invoice / Receipt structure (Step 11) */}
      <div id="printable-receipt" className="bg-white rounded-2xl border border-slate-200 shadow-sm overflow-hidden text-slate-800">
        {/* Invoice Header */}
        <div className="bg-slate-900 text-slate-100 p-6 flex flex-col sm:flex-row justify-between items-start sm:items-center gap-4">
          <div>
            <span className="text-[10px] font-bold text-indigo-400 uppercase tracking-widest block mb-1">Tax Invoice & Receipt</span>
            <h3 className="font-sans font-bold text-lg">Commercial CoSpace Network</h3>
            <p className="text-[10px] text-slate-400">GST Registration: GSTIN-27AAACC4109D1ZP</p>
          </div>
          <div className="text-left sm:text-right">
            <span className="text-[10px] text-slate-400 block font-bold uppercase">Booking Date</span>
            <span className="font-semibold text-xs text-white">{booking.bookingDate}</span>
          </div>
        </div>

        <div className="p-6 md:p-8 space-y-6">
          {/* Tenant Details VS Operator Details */}
          <div className="grid grid-cols-1 sm:grid-cols-2 gap-6 text-xs border-b border-slate-100 pb-5">
            <div>
              <h4 className="text-slate-400 font-bold uppercase tracking-wider text-[10px] mb-2">Billed To (Tenant)</h4>
              <p className="font-bold text-slate-800 text-sm">{booking.userName}</p>
              <p className="text-slate-500 mt-1">{booking.userPhone}</p>
              <p className="text-slate-500">{booking.userEmail}</p>
              {booking.userName && <p className="text-slate-400 font-mono mt-0.5">Org: Business Workspace Partner</p>}
            </div>

            <div>
              <h4 className="text-slate-400 font-bold uppercase tracking-wider text-[10px] mb-2">Property Channel Partner</h4>
              <p className="font-bold text-slate-800 text-sm">Operator: {property.ownerName}</p>
              <p className="text-slate-500 mt-1">Direct: {property.ownerPhone}</p>
              <p className="text-slate-500">Facility Address: {property.address}, {property.city}</p>
            </div>
          </div>

          {/* Reserved Space Specifications */}
          <div className="space-y-3">
            <h4 className="text-slate-400 font-bold uppercase tracking-wider text-[10px] block">Space Reserved Description</h4>
            <div className="flex gap-4 p-4 bg-slate-50 rounded-xl border">
              <img
                src={property.image}
                alt={property.name}
                className="h-16 w-16 object-cover rounded-lg shrink-0"
                referrerPolicy="no-referrer"
              />
              <div className="space-y-1">
                <h5 className="font-semibold text-xs text-slate-800">{property.name}</h5>
                <div className="flex flex-wrap gap-x-4 gap-y-1 text-[11px] text-slate-500">
                  <span className="flex items-center gap-1">
                    <Calendar size={12} />
                    <span>Date: {booking.date}</span>
                  </span>
                  <span className="flex items-center gap-1">
                    <Clock size={12} />
                    <span>Time: {booking.timeSlot}</span>
                  </span>
                  <span className="flex items-center gap-1 font-semibold text-indigo-700 capitalize">
                    Model: {booking.duration}
                  </span>
                </div>
              </div>
            </div>
          </div>

          {/* QR Code and Invoice ledger block side-by-side */}
          <div className="flex flex-col md:flex-row justify-between items-start gap-6 border-t border-slate-100 pt-5">
            {/* Real Receipt QR Code */}
            <div className="flex items-center gap-4 bg-slate-50 p-4 rounded-xl border border-dashed border-slate-200">
              <div className="bg-white p-2 rounded-lg border">
                <svg className="h-20 w-20" viewBox="0 0 100 100">
                  <rect x="0" y="0" width="25" height="25" fill="#4f46e5" />
                  <rect x="5" y="5" width="15" height="15" fill="white" />
                  <rect x="75" y="0" width="25" height="25" fill="#4f46e5" />
                  <rect x="80" y="5" width="15" height="15" fill="white" />
                  <rect x="0" y="75" width="25" height="25" fill="#4f46e5" />
                  <rect x="5" y="80" width="15" height="15" fill="white" />
                  <rect x="35" y="10" width="10" height="10" fill="#1e293b" />
                  <rect x="50" y="30" width="15" height="15" fill="#4f46e5" />
                  <rect x="80" y="45" width="10" height="10" fill="#1e293b" />
                  <rect x="40" y="75" width="10" height="10" fill="#1e293b" />
                  <rect x="75" y="75" width="10" height="10" fill="#1e293b" />
                </svg>
              </div>
              <div className="space-y-1">
                <span className="text-[10px] font-bold uppercase tracking-wider text-slate-400 block">QR Code Receipt</span>
                <p className="text-[11px] text-slate-600 leading-snug">Present this scanned QR Code at workspace reception desk.</p>
                <span className="font-mono text-[9px] text-indigo-600 font-bold block">{booking.qrCodeValue}</span>
              </div>
            </div>

            {/* Financial Ledger */}
            <div className="w-full md:w-64 space-y-2 text-xs">
              <div className="flex justify-between text-slate-500">
                <span>Lease Subtotal</span>
                <span className="font-mono">{property.country === 'USA' ? '$' : '₹'}{booking.subtotal.toLocaleString()}</span>
              </div>
              <div className="flex justify-between text-slate-500">
                <span>GST (18% Integrated)</span>
                <span className="font-mono">{property.country === 'USA' ? '$' : '₹'}{booking.taxes.toLocaleString()}</span>
              </div>
              <div className="flex justify-between text-slate-500">
                <span>Processing fee</span>
                <span className="font-mono text-emerald-600">FREE</span>
              </div>
              <hr className="border-slate-100" />
              <div className="flex justify-between text-sm font-bold text-slate-800">
                <span>Amount Paid</span>
                <span className="text-indigo-650 font-mono font-bold text-base">{property.country === 'USA' ? '$' : '₹'}{booking.totalAmount.toLocaleString()}</span>
              </div>
              <div className="text-right text-[9px] text-emerald-600 font-bold uppercase tracking-wide">
                ● Transaction Status: PAID ({booking.paymentMethod})
              </div>
            </div>
          </div>
        </div>

        {/* Receipt footer */}
        <div className="bg-slate-50 p-4 border-t border-slate-150 text-center text-[10px] text-slate-400 font-mono">
          © Commercial CoSpace Portal • Generated securely via automatic ledger.
        </div>
      </div>

      {/* Action buttons */}
      <div className="flex flex-wrap gap-3 justify-end">
        <button
          id="print-receipt-btn"
          onClick={handlePrint}
          className="flex items-center gap-1.5 px-4 py-2 border border-slate-200 hover:bg-slate-50 text-slate-700 rounded-xl text-xs font-semibold select-none cursor-pointer"
        >
          <Printer size={13} />
          <span>Print/Download Invoice PDF</span>
        </button>

        <button
          id="goto-mybookings-btn"
          onClick={onGoToMyBookings}
          className="flex items-center gap-1.5 bg-indigo-600 hover:bg-indigo-700 text-white px-5 py-2.5 rounded-xl text-xs font-semibold transition-all shadow-xs cursor-pointer"
        >
          <span>View My Bookings panel</span>
          <ArrowRight size={13} />
        </button>
      </div>
    </div>
  );
}
