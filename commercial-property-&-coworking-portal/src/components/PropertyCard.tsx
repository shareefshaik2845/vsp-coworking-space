import React from 'react';
import { Property } from '../types';
import { MapPin, Users, Star, ShieldCheck, ArrowRight, CornerDownRight, Award, Layers } from 'lucide-react';

interface PropertyCardProps {
  property: Property;
  onViewDetails: (property: Property) => void;
  isCompared?: boolean;
  onToggleCompare?: () => void;
}

const PropertyCard: React.FC<PropertyCardProps> = ({ 
  property, 
  onViewDetails, 
  isCompared = false, 
  onToggleCompare = () => {} 
}) => {
  // Format price based on nationality / category
  const getPriceLabel = () => {
    const isIndia = property.country === 'India';
    const currency = isIndia ? '₹' : '$';
    
    if (property.category === 'buy_residential' || property.category === 'buy_commercial') {
      let formattedPrice = '';
      if (isIndia) {
        if (property.price >= 10000000) {
          formattedPrice = `${(property.price / 10000000).toFixed(2)} Crore`;
        } else {
          formattedPrice = `${(property.price / 100000).toFixed(2)} Lakh`;
        }
      } else {
        formattedPrice = `${(property.price / 1000000).toFixed(1)} Million`;
      }
      return (
        <div className="flex flex-col">
          <span className="text-[10px] text-slate-400 font-medium uppercase tracking-wider">Purchase Price</span>
          <span className="text-sm font-bold text-emerald-600 font-mono">
            {currency}{formattedPrice}
          </span>
        </div>
      );
    }
    
    // Rent Commercial or Coworking Hour/Day rates
    const label = property.category === 'coworking' ? 'Visit / Slot' : 'Month';
    const finalPrice = property.price.toLocaleString();
    return (
      <div className="flex flex-col">
        <span className="text-[10px] text-slate-450 uppercase tracking-widest font-semibold">Starting Rate</span>
        <div className="flex items-baseline gap-0.5">
          <span className="text-sm font-bold text-slate-900 font-mono">{currency}{finalPrice}</span>
          <span className="text-[10px] text-slate-500 font-medium">/{label}</span>
        </div>
      </div>
    );
  };

  return (
    <div 
      className={`group bg-white rounded-2xl border transition-all duration-300 flex flex-col overflow-hidden h-full ${
        isCompared 
          ? 'border-amber-400 ring-2 ring-amber-400/20 shadow-md' 
          : 'border-slate-100 hover:border-slate-200 hover:shadow-lg'
      }`}
    >
      {/* Property Image & Badges */}
      <div className="relative h-44 overflow-hidden bg-slate-150">
        <img
          src={property.image}
          alt={property.name}
          className="w-full h-full object-cover transition-transform duration-500 group-hover:scale-105"
          referrerPolicy="no-referrer"
        />
        
        {/* Verification Tag */}
        <div className="absolute top-3 left-3 flex flex-col gap-1">
          {property.isVerified ? (
            <span className="inline-flex items-center gap-1 bg-emerald-500 text-white font-sans text-[10px] font-bold px-2 py-0.5 rounded-md shadow-sm">
              <ShieldCheck size={11} className="text-white" />
              Verified Listing
            </span>
          ) : (
            <span className="inline-flex items-center gap-1 bg-slate-700/90 text-white font-sans text-[10px] font-bold px-2 py-0.5 rounded-md shadow-sm">
              Pending Admin Approval
            </span>
          )}

          {property.isFeatured && (
            <span className="inline-flex items-center gap-1 bg-indigo-600 text-white text-[10px] font-bold px-2 py-0.5 rounded-md shadow-sm">
              ★ Featured Area
            </span>
          )}

          {property.isPremium && (
            <span className="inline-flex items-center gap-1 bg-amber-500 text-white text-[10px] font-bold px-2 py-0.5 rounded-md shadow-sm">
              🏆 Premium Asset
            </span>
          )}
        </div>

        {/* Compare Checkbox Button on Image */}
        <button
          onClick={(e) => {
            e.stopPropagation();
            onToggleCompare();
          }}
          className={`absolute top-3 right-3 p-1.5 rounded-full backdrop-blur-md transition-all cursor-pointer ${
            isCompared 
              ? 'bg-amber-500 text-white shadow-md' 
              : 'bg-white/80 hover:bg-white text-slate-700 shadow-xs'
          }`}
          title="Toggle Compare"
        >
          <Layers size={13} />
        </button>

        {/* Subtype Badge */}
        <span className="absolute bottom-3 right-3 bg-slate-950/80 backdrop-blur-xs text-white text-[10px] font-semibold tracking-wide px-2 py-0.5 rounded-md">
          {property.subtype}
        </span>
      </div>

      {/* Card Content info */}
      <div className="p-4 flex-1 flex flex-col justify-between space-y-3">
        <div className="space-y-1">
          
          {/* Location & Star Rating */}
          <div className="flex justify-between items-center text-xs">
            <div className="flex items-center gap-1 text-slate-500 font-medium truncate max-w-[70%]">
              <MapPin size={12} className="text-slate-400 shrink-0" />
              <span className="truncate">{property.area ?? property.city}, {property.state}</span>
            </div>
            
            <div className="flex items-center gap-0.5 font-bold text-amber-505 font-mono text-[10px] bg-amber-50 px-1.5 py-0.5 rounded">
              <span>★ {property.rating.toFixed(1)}</span>
            </div>
          </div>

          {/* Asset Title */}
          <h4 className="font-sans font-semibold text-slate-800 text-xs md:text-sm group-hover:text-indigo-600 transition-colors line-clamp-1 title" title={property.name}>
            {property.name}
          </h4>

          {/* Address Line */}
          <p className="text-[11px] text-slate-400 line-clamp-1">{property.address}</p>

          {/* Amenities or description Snippet */}
          <div className="flex flex-wrap gap-1 pt-1.5 overflow-hidden max-h-12">
            {property.amenities.slice(0, 3).map((am) => (
              <span key={am} className="text-[9px] bg-slate-100 text-slate-600 px-2 py-0.5 rounded-md font-sans">
                {am}
              </span>
            ))}
            {property.seatingCapacity && (
              <span className="text-[9px] bg-emerald-55 text-emerald-700 font-semibold px-2 py-0.5 rounded-md">
                Cap: {property.seatingCapacity} Seats
              </span>
            )}
          </div>

        </div>

        {/* Pricing tag & CTA Button */}
        <div className="flex items-center justify-between pt-3 border-t border-slate-100">
          <div>
            {getPriceLabel()}
          </div>

          <button
            id={`view-details-${property.id}`}
            onClick={() => onViewDetails(property)}
            className="flex items-center gap-1 bg-indigo-600 hover:bg-indigo-700 text-white rounded-lg px-3 py-1.5 text-xs font-semibold select-none cursor-pointer scale-100 hover:scale-[1.02] active:scale-95 transition-all duration-200"
          >
            <span>View Detail</span>
            <ArrowRight size={12} />
          </button>
        </div>

      </div>
    </div>
  );
};

export default PropertyCard;
