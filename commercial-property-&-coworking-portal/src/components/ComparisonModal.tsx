import React from 'react';
import { Property } from '../types';
import { X, ShieldCheck, Star } from 'lucide-react';

interface ComparisonModalProps {
  properties: Property[];
  onClose: () => void;
  onRemove: (id: string) => void;
}

export default function ComparisonModal({ properties, onClose, onRemove }: ComparisonModalProps) {
  return (
    <div className="fixed inset-0 z-50 bg-slate-900/60 backdrop-blur-xs flex items-center justify-center p-4">
      <div className="bg-white rounded-3xl border border-slate-100 shadow-2xl max-w-5xl w-full flex flex-col overflow-hidden animate-scaleIn max-h-[90vh]">
        
        {/* Header */}
        <div className="p-6 bg-slate-50 border-b border-slate-150 flex justify-between items-center shrink-0">
          <div>
            <h3 className="font-sans font-bold text-base text-slate-900">Side-by-Side Property Comparison Matrix</h3>
            <p className="text-xs text-slate-500">Analyze rates, facilities, ratings, and locations to choose the ideal corporate branch.</p>
          </div>
          <button 
            id="close-compare-modal-btn"
            onClick={onClose} 
            className="p-1.5 bg-white border hover:bg-slate-50 rounded-full text-slate-500 hover:text-slate-950 transition-colors cursor-pointer"
          >
            <X size={18} />
          </button>
        </div>

        {/* Matrix Area */}
        <div className="p-6 overflow-x-auto flex-1">
          {properties.length === 0 ? (
            <div className="text-center py-12 space-y-2">
              <span className="text-3xl block">📋</span>
              <p className="text-sm font-semibold text-slate-700">No properties selected for comparison</p>
              <p className="text-xs text-slate-400">Toggle the compare checkbox icon on any property card to select them here.</p>
            </div>
          ) : (
            <div className="min-w-[600px] grid grid-cols-12 gap-4">
              
              {/* Row: Feature Headers (Left Label block) */}
              <div className="col-span-3 space-y-8 pt-44 text-xs font-bold text-slate-400 uppercase tracking-widest font-mono">
                <div className="h-10 flex items-center">Country / City</div>
                <div className="h-10 flex items-center border-t border-slate-100">Category / Type</div>
                <div className="h-10 flex items-center border-t border-slate-100">Valuation Price</div>
                <div className="h-10 flex items-center border-t border-slate-100">Seating Cap</div>
                <div className="h-10 flex items-center border-t border-slate-100">Quality Rating</div>
                <div className="h-24 flex items-start pt-3 border-t border-slate-100">Core Amenities</div>
              </div>

              {/* Rows: Properties Columns */}
              {properties.map((prop) => {
                const isIndia = prop.country === 'India';
                const currency = isIndia ? '₹' : '$';

                return (
                  <div 
                    key={prop.id} 
                    className="col-span-3 bg-slate-50/50 p-4 rounded-2xl border border-slate-150 space-y-8 flex flex-col relative"
                  >
                    {/* Floating Remove Button */}
                    <button
                      onClick={() => onRemove(prop.id)}
                      className="absolute top-2 right-2 p-1 bg-white hover:bg-rose-50 border border-slate-200 hover:border-rose-250 hover:text-rose-600 rounded-full text-slate-450 transition-all cursor-pointer"
                      title="Remove from comparison"
                    >
                      <X size={12} />
                    </button>

                    {/* Image & Title Card */}
                    <div className="h-36 space-y-2">
                      <img 
                        src={prop.image} 
                        alt={prop.name} 
                        className="w-full h-20 object-cover rounded-xl border bg-slate-250 truncate"
                        referrerPolicy="no-referrer"
                      />
                      <h4 className="font-bold text-slate-805 text-xs sm:text-sm line-clamp-2 leading-tight">
                        {prop.name}
                      </h4>
                    </div>

                    {/* Region */}
                    <div className="h-10 flex items-center text-xs font-medium text-slate-700">
                      {prop.country === 'USA' ? '🇺🇸' : '🇮🇳'} {prop.area ? `${prop.area}, ` : ''}{prop.city}
                    </div>

                    {/* Category */}
                    <div className="h-10 flex items-center text-xs text-slate-650 capitalize border-t border-slate-100">
                      {prop.category.replace('_', ' ')} ({prop.subtype})
                    </div>

                    {/* Pricing */}
                    <div className="h-10 flex items-center text-xs font-bold text-emerald-700 border-t border-slate-100 font-mono">
                      {currency}{prop.price.toLocaleString()}
                    </div>

                    {/* Capacity */}
                    <div className="h-10 flex items-center text-xs text-slate-650 border-t border-slate-100">
                      {prop.seatingCapacity ? `${prop.seatingCapacity} Workspace Seats` : 'Full Building/Plot'}
                    </div>

                    {/* Rating */}
                    <div className="h-10 flex items-center text-xs border-t border-slate-100">
                      <span className="inline-flex items-center gap-1 font-bold text-amber-600 bg-amber-50 px-2 py-0.5 rounded">
                        ★ {prop.rating.toFixed(1)}
                      </span>
                    </div>

                    {/* Amenities list */}
                    <div className="h-24 flex flex-wrap gap-1 content-start border-t border-slate-100 pt-3 overflow-y-auto">
                      {prop.amenities.map((am) => (
                        <span 
                          key={am} 
                          className="bg-white border text-[9px] text-slate-600 px-1.5 py-0.5 rounded font-sans"
                        >
                          {am}
                        </span>
                      ))}
                    </div>

                  </div>
                );
              })}

            </div>
          )}
        </div>

        {/* Footer */}
        <div className="p-4.5 bg-slate-50 border-t border-slate-150 text-center text-xs text-slate-400 font-mono shrink-0">
          VSP Coworking Hub • Standard Platform Comparison Tool
        </div>

      </div>
    </div>
  );
}
