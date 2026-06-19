import React, { useState } from 'react';
import { Booking, Property } from '../types';
import { Calendar, Clock, MapPin, IndianRupee, AlertCircle, XCircle, RotateCcw, FileSpreadsheet, Eye, Printer, CheckCircle } from 'lucide-react';

interface TenantBookingsProps {
  bookings: Booking[];
  properties: Property[];
  onCancelBooking: (bookingId: string) => void;
  onRescheduleBooking: (bookingId: string, newDate: string, newSlot: string) => void;
  onViewInvoice: (booking: Booking) => void;
}

export default function TenantBookings({
  bookings,
  properties,
  onCancelBooking,
  onRescheduleBooking,
  onViewInvoice
}: TenantBookingsProps) {
  const [reschedulingId, setReschedulingId] = useState<string | null>(null);
  const [newDate, setNewDate] = useState('2026-07-15');
  const [newSlot, setNewSlot] = useState('11:00 AM - 12:00 PM');

  const availableSlotsList = [
    '09:00 AM - 10:00 AM',
    '10:00 AM - 11:00 AM',
    '11:00 AM - 12:00 PM',
    '12:00 PM - 01:00 PM',
    '01:00 PM - 02:00 PM',
    '02:00 PM - 03:00 PM',
    '03:00 PM - 04:00 PM',
    '04:00 PM - 05:00 PM'
  ];

  const handleRescheduleSubmit = (e: React.FormEvent, bookingId: string) => {
    e.preventDefault();
    onRescheduleBooking(bookingId, newDate, newSlot);
    setReschedulingId(null);
  };

  return (
    <div className="space-y-6">
      <div className="border-b border-slate-100 pb-4 mb-4">
        <h2 className="font-sans font-semibold text-lg text-slate-900">Step 12: My Bookings & Contracts Tracker</h2>
        <p className="text-xs text-slate-500">View real-time tenancy contracts, cancel leases, or adjust timings dynamically.</p>
      </div>

      {bookings.length === 0 ? (
        <div className="bg-slate-50 border border-slate-200 rounded-2xl p-8 text-center max-w-md mx-auto space-y-3">
          <AlertCircle size={32} className="text-slate-400 mx-auto" />
          <h3 className="font-semibold text-slate-700 text-sm">No bookings scheduled yet</h3>
          <p className="text-xs text-slate-400">Apply custom filters on our commercial pool and execute your first booking.</p>
        </div>
      ) : (
        <div className="space-y-4">
          {bookings.map((booking) => {
            const isRescheduling = reschedulingId === booking.id;
            
            return (
              <div 
                key={booking.id}
                className="bg-white rounded-2xl border border-slate-100 shadow-xs hover:shadow-sm overflow-hidden transition-all p-5 flex flex-col md:flex-row gap-5 justify-between items-start md:items-center"
              >
                {/* Left side: Property name, date, time slot, duration */}
                <div className="flex gap-4 items-center">
                  <img
                    src={booking.propertyImage}
                    alt={booking.propertyName}
                    className="h-16 w-16 object-cover rounded-xl"
                    referrerPolicy="no-referrer"
                  />
                  <div className="space-y-1">
                    <div className="flex items-center gap-2">
                      <span className="text-[10px] bg-slate-100 text-slate-600 px-2 py-0.5 rounded font-mono font-bold">
                        {booking.id}
                      </span>
                      <span className={`px-2 py-0.5 rounded text-[10px] uppercase font-bold tracking-wide ${
                        booking.status === 'accepted' ? 'bg-emerald-50 text-emerald-700 border border-emerald-100' :
                        booking.status === 'pending' ? 'bg-amber-50 text-amber-700 border border-amber-100' :
                        booking.status === 'rejected' ? 'bg-rose-50 text-rose-700 border border-rose-100' :
                        'bg-slate-100 text-slate-600'
                      }`}>
                        {booking.status}
                      </span>
                    </div>

                    <h4 className="font-semibold text-slate-800 text-xs md:text-sm line-clamp-1">{booking.propertyName}</h4>
                    
                    <div className="flex flex-wrap gap-x-3.5 gap-y-1 text-slate-500 font-medium text-[11px] pt-0.5">
                      <span className="flex items-center gap-1">
                        <Calendar size={12} className="text-slate-400" />
                        <span>{booking.date}</span>
                      </span>
                      <span className="flex items-center gap-1">
                        <Clock size={12} className="text-slate-400" />
                        <span>{booking.timeSlot}</span>
                      </span>
                      <span className="text-indigo-600 capitalize">Model: {booking.duration}</span>
                    </div>
                  </div>
                </div>

                {/* Right side: Amount, Action triggers */}
                <div className="w-full md:w-auto flex flex-col sm:flex-row md:flex-col items-stretch sm:items-center md:items-end justify-between md:justify-center gap-4 border-t sm:border-0 pt-4 sm:pt-0">
                  <div className="flex flex-col text-left sm:text-right md:text-right">
                    <span className="text-[10px] text-slate-400 uppercase font-bold tracking-wider">Total Value Paid</span>
                    <span className="text-sm font-bold text-slate-800 font-mono">₹{booking.totalAmount.toLocaleString()}</span>
                  </div>

                  {/* Actions buttons */}
                  {!isRescheduling ? (
                    <div className="flex flex-wrap gap-2">
                      {booking.status !== 'cancelled' && booking.status !== 'rejected' && (
                        <>
                          {/* Cancel Booking Action */}
                          <button
                            id={`cancel-btn-${booking.id}`}
                            onClick={() => onCancelBooking(booking.id)}
                            className="flex items-center gap-1 px-3 py-1.5 border border-rose-200 hover:bg-rose-50 text-rose-700 rounded-lg text-xs font-semibold cursor-pointer"
                          >
                            <XCircle size={12} />
                            <span>Cancel Booking</span>
                          </button>

                          {/* Reschedule Trigger */}
                          <button
                            id={`reschedule-trigger-${booking.id}`}
                            onClick={() => setReschedulingId(booking.id)}
                            className="flex items-center gap-1 px-3 py-1.5 border border-slate-200 hover:bg-slate-100 text-slate-700 rounded-lg text-xs font-semibold cursor-pointer"
                          >
                            <RotateCcw size={12} />
                            <span>Reschedule</span>
                          </button>
                        </>
                      )}

                      {/* View receipt invoice */}
                      <button
                        id={`view-invoice-${booking.id}`}
                        onClick={() => onViewInvoice(booking)}
                        className="flex items-center gap-1 px-3 py-1.5 bg-slate-900 hover:bg-slate-800 text-white rounded-lg text-xs font-semibold cursor-pointer"
                      >
                        <Eye size={12} />
                        <span>View Invoice</span>
                      </button>
                    </div>
                  ) : (
                    /* Rescheduling Form Display */
                    <form 
                      onSubmit={(e) => handleRescheduleSubmit(e, booking.id)} 
                      className="bg-slate-50 border border-slate-150 p-3.5 rounded-xl space-y-3.5 w-full max-w-sm"
                    >
                      <span className="text-[10px] font-bold text-slate-400 uppercase tracking-widest block">Reschedule Timings</span>
                      
                      <div className="grid grid-cols-2 gap-2">
                        <div>
                          <label className="text-[9px] text-slate-400 font-bold uppercase mb-1 block">New Date</label>
                          <input
                            type="date"
                            value={newDate}
                            onChange={(e) => setNewDate(e.target.value)}
                            className="bg-white border rounded px-2 py-1 text-xs w-full text-slate-700"
                          />
                        </div>
                        <div>
                          <label className="text-[9px] text-slate-400 font-bold uppercase mb-1 block">New Slot</label>
                          <select
                            value={newSlot}
                            onChange={(e) => setNewSlot(e.target.value)}
                            className="bg-white border rounded px-2 py-1 text-xs w-full text-slate-700"
                          >
                            {availableSlotsList.map(s => (
                              <option key={s} value={s}>{s}</option>
                            ))}
                          </select>
                        </div>
                      </div>

                      <div className="flex gap-2 justify-end pt-1">
                        <button
                          type="button"
                          onClick={() => setReschedulingId(null)}
                          className="px-2.5 py-1.5 text-xs text-slate-400 hover:text-slate-600 font-semibold"
                        >
                          Cancel
                        </button>
                        <button
                          id={`reschedule-submit-${booking.id}`}
                          type="submit"
                          className="bg-indigo-600 hover:bg-indigo-700 text-white px-3.5 py-1.5 text-xs font-semibold rounded-lg shadow-xs cursor-pointer"
                        >
                          Confirm Timing
                        </button>
                      </div>
                    </form>
                  )}
                </div>
              </div>
            );
          })}
        </div>
      )}
    </div>
  );
}
