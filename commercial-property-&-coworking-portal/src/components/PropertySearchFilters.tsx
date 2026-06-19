import React, { useState, useEffect } from 'react';
import { AMENITIES_LIST, LOCATION_STRUCTURE } from '../data/mockData';
import { PropertyCategory, PropertySubtype } from '../types';
import { Search, MapPin, Users, SlidersHorizontal, DollarSign, ShieldCheck, Star, Award, Columns } from 'lucide-react';

interface PropertySearchFiltersProps {
  searchQuery: string;
  setSearchQuery: (val: string) => void;
  selectedCategory: PropertyCategory | 'all';
  setSelectedCategory: (val: PropertyCategory | 'all') => void;
  selectedSubtype: string;
  setSelectedSubtype: (val: string) => void;
  
  // Location Hierarchy
  selectedCountry: 'All' | 'USA' | 'India';
  setSelectedCountry: (val: 'All' | 'USA' | 'India') => void;
  selectedState: string;
  setSelectedState: (val: string) => void;
  selectedCity: string;
  setSelectedCity: (val: string) => void;
  selectedArea: string;
  setSelectedArea: (val: string) => void;

  capacityFilter: number;
  setCapacityFilter: (val: number) => void;
  budgetMax: number;
  setBudgetMax: (val: number) => void;
  selectedAmenities: string[];
  toggleAmenity: (amenity: string) => void;
  
  // Custom badges filters
  filterVerifiedOnly: boolean;
  setFilterVerifiedOnly: (val: boolean) => void;
  filterFeaturedOnly: boolean;
  setFilterFeaturedOnly: (val: boolean) => void;
  filterPremiumOnly: boolean;
  setFilterPremiumOnly: (val: boolean) => void;

  showAdvanced: boolean;
  setShowAdvanced: (val: boolean) => void;

  // Comparison List
  comparisonCount: number;
  onOpenComparison: () => void;
}

export default function PropertySearchFilters({
  searchQuery,
  setSearchQuery,
  selectedCategory,
  setSelectedCategory,
  selectedSubtype,
  setSelectedSubtype,
  
  selectedCountry,
  setSelectedCountry,
  selectedState,
  setSelectedState,
  selectedCity,
  setSelectedCity,
  selectedArea,
  setSelectedArea,

  capacityFilter,
  setCapacityFilter,
  budgetMax,
  setBudgetMax,
  selectedAmenities,
  toggleAmenity,

  filterVerifiedOnly,
  setFilterVerifiedOnly,
  filterFeaturedOnly,
  setFilterFeaturedOnly,
  filterPremiumOnly,
  setFilterPremiumOnly,

  showAdvanced,
  setShowAdvanced,

  comparisonCount,
  onOpenComparison,
}: PropertySearchFiltersProps) {

  // Auto-reset state, city, area when country changes to guarantee valid combination
  const handleCountryChange = (country: 'All' | 'USA' | 'India') => {
    setSelectedCountry(country);
    setSelectedState('All States');
    setSelectedCity('All Cities');
    setSelectedArea('All Areas');
  };

  // Obtain available states/cities/areas context
  const getStates = () => {
    if (selectedCountry === 'USA') return ['Texas', 'Michigan'];
    if (selectedCountry === 'India') return ['Hyderabad', 'Bengaluru', 'Pune', 'Delhi', 'Mumbai'];
    return [];
  };

  const getCities = () => {
    if (selectedCountry === 'USA' && selectedState !== 'All States') {
      return (LOCATION_STRUCTURE.USA as any)[selectedState] || [];
    }
    if (selectedCountry === 'India' && selectedState !== 'All States') {
      return [selectedState]; // Because India lists state hubs as major cities
    }
    return [];
  };

  const getAreas = () => {
    if (selectedCountry === 'India' && selectedState !== 'All States') {
      return (LOCATION_STRUCTURE.India as any)[selectedState] || [];
    }
    return [];
  };

  // Standard subtypes grouped by category for easy selection
  const categorySubtypes: Record<PropertyCategory, string[]> = {
    buy_residential: ['Apartment', 'Villa', 'Independent House', 'Plot'],
    buy_commercial: ['Office Space', 'Commercial Building', 'Retail Shop', 'Warehouse', 'Business Center', 'Commercial Plot'],
    rent_commercial: ['Office Spaces', 'Coworking Spaces', 'Meeting Rooms', 'Conference Rooms', 'Commercial Buildings', 'Retail Spaces', 'Warehouses', 'Business Centers'],
    coworking: ['Hot Desk', 'Dedicated Desk', 'Private Cabin', 'Meeting Room', 'Conference Room', 'Event Space']
  };

  return (
    <div className="bg-white rounded-2xl border border-slate-100 shadow-xl p-6 space-y-6">
      
      {/* Search Mode Tabs */}
      <div>
        <div className="flex flex-wrap justify-between items-center gap-3 mb-4">
          <label className="text-[11px] font-bold uppercase tracking-wider text-slate-400">
            Select Offering Type
          </label>
          
          {comparisonCount > 0 && (
            <button
              id="compare-properties-bar-btn"
              onClick={onOpenComparison}
              className="flex items-center gap-1.5 px-3 py-1 bg-amber-50 border border-amber-200 text-amber-800 rounded-lg text-xs font-semibold hover:bg-amber-100 transition-all cursor-pointer"
            >
              <Columns size={12} className="text-amber-500" />
              <span>Compare Properties ({comparisonCount})</span>
            </button>
          )}
        </div>

        <div className="grid grid-cols-2 sm:grid-cols-5 gap-2">
          <button
            onClick={() => { setSelectedCategory('all'); setSelectedSubtype('all'); }}
            className={`px-3 py-2.5 rounded-xl border text-xs font-semibold transition-all cursor-pointer text-center ${
              selectedCategory === 'all'
                ? 'bg-indigo-600 text-white border-indigo-600 shadow-md shadow-indigo-100'
                : 'bg-slate-55 hover:bg-slate-100 text-slate-700 border-slate-200'
            }`}
          >
            🏢 All Listings
          </button>
          <button
            onClick={() => { setSelectedCategory('coworking'); setSelectedSubtype('all'); }}
            className={`px-3 py-2.5 rounded-xl border text-xs font-semibold transition-all cursor-pointer text-center ${
              selectedCategory === 'coworking'
                ? 'bg-indigo-600 text-white border-indigo-600 shadow-md shadow-indigo-100'
                : 'bg-slate-55 hover:bg-slate-100 text-slate-700 border-slate-200'
            }`}
          >
            💻 Book Coworking
          </button>
          <button
            onClick={() => { setSelectedCategory('buy_residential'); setSelectedSubtype('all'); }}
            className={`px-3 py-2.5 rounded-xl border text-xs font-semibold transition-all cursor-pointer text-center ${
              selectedCategory === 'buy_residential'
                ? 'bg-indigo-600 text-white border-indigo-600 shadow-md shadow-indigo-100'
                : 'bg-slate-55 hover:bg-slate-100 text-slate-700 border-slate-200'
            }`}
          >
            🏡 Buy Residential
          </button>
          <button
            onClick={() => { setSelectedCategory('buy_commercial'); setSelectedSubtype('all'); }}
            className={`px-3 py-2.5 rounded-xl border text-xs font-semibold transition-all cursor-pointer text-center ${
              selectedCategory === 'buy_commercial'
                ? 'bg-indigo-600 text-white border-indigo-600 shadow-md shadow-indigo-100'
                : 'bg-slate-55 hover:bg-slate-100 text-slate-700 border-slate-200'
            }`}
          >
            🏭 Buy Commercial
          </button>
          <button
            onClick={() => { setSelectedCategory('rent_commercial'); setSelectedSubtype('all'); }}
            className={`px-3 py-2.5 rounded-xl border text-xs font-semibold transition-all cursor-pointer text-center ${
              selectedCategory === 'rent_commercial'
                ? 'bg-indigo-600 text-white border-indigo-600 shadow-md shadow-indigo-100'
                : 'bg-slate-55 hover:bg-slate-100 text-slate-700 border-slate-200'
            }`}
          >
            🔑 Rent Commercial
          </button>
        </div>
      </div>

      {/* Dynamic Subtype Row */}
      {selectedCategory !== 'all' && (
        <div className="bg-slate-50 p-3 rounded-xl border border-slate-100 space-y-2">
          <span className="text-[10px] font-bold uppercase tracking-wider text-slate-400 block">Specific Types For Category</span>
          <div className="flex flex-wrap gap-1.5">
            <button
              onClick={() => setSelectedSubtype('all')}
              className={`px-3 py-1.5 rounded-lg text-xs font-medium cursor-pointer transition-all ${
                selectedSubtype === 'all'
                  ? 'bg-white text-indigo-700 font-bold border border-indigo-200 shadow-sm'
                  : 'text-slate-600 hover:text-slate-900 hover:bg-white/55'
              }`}
            >
              All {selectedCategory.replace('_', ' ')}
            </button>
            {categorySubtypes[selectedCategory as PropertyCategory]?.map((sub) => (
              <button
                key={sub}
                onClick={() => setSelectedSubtype(sub)}
                className={`px-3 py-1.5 rounded-lg text-xs font-medium cursor-pointer transition-all ${
                  selectedSubtype === sub
                    ? 'bg-white text-indigo-700 font-bold border border-indigo-200 shadow-sm'
                    : 'text-slate-600 hover:text-slate-900 hover:bg-white/55'
                }`}
              >
                {sub}
              </button>
            ))}
          </div>
        </div>
      )}

      {/* Basic Search & Core Location Dropdown */}
      <div className="grid grid-cols-1 lg:grid-cols-12 gap-3.5">
        
        {/* Name Keywords text search */}
        <div className="lg:col-span-4 relative">
          <span className="absolute left-3.5 top-3.5 text-slate-400">
            <Search size={16} />
          </span>
          <input
            id="vsp-text-search-query"
            type="text"
            value={searchQuery}
            onChange={(e) => setSearchQuery(e.target.value)}
            className="w-full pl-10 pr-4 py-2.5 bg-slate-50 border border-slate-200 rounded-xl text-sm focus:outline-none focus:border-indigo-500 focus:bg-white text-slate-800 transition-all placeholder-slate-400"
            placeholder="Search matching title, building, spaces..."
          />
        </div>

        {/* Country Selector */}
        <div className="lg:col-span-2 relative">
          <select
            id="vsp-country-selector"
            value={selectedCountry}
            onChange={(e) => handleCountryChange(e.target.value as any)}
            className="w-full px-3.5 py-2.5 bg-slate-50 border border-slate-200 rounded-xl text-sm focus:outline-none focus:border-indigo-500 focus:bg-white text-slate-800 transition-all select-none appearance-none"
          >
            <option value="All">All Countries</option>
            <option value="USA">USA 🇺🇸</option>
            <option value="India">India 🇮🇳</option>
          </select>
        </div>

        {/* State/Major Hub Selector (Texas/Michigan for USA; cities list for India) */}
        <div className="lg:col-span-2.5 relative">
          <select
            id="vsp-state-selector"
            disabled={selectedCountry === 'All'}
            value={selectedState}
            onChange={(e) => {
              setSelectedState(e.target.value);
              setSelectedCity('All Cities');
              setSelectedArea('All Areas');
            }}
            className="w-full px-3.5 py-2.5 bg-slate-50 disabled:bg-slate-100 disabled:text-slate-400 border border-slate-200 rounded-xl text-sm focus:outline-none focus:border-indigo-500 focus:bg-white text-slate-800 transition-all"
          >
            <option value="All States">
              {selectedCountry === 'USA' ? 'All States (Texas/MI)' : selectedCountry === 'India' ? 'All Metro Cities' : 'Select Country First'}
            </option>
            {getStates().map((st) => (
              <option key={st} value={st}>{st}</option>
            ))}
          </select>
        </div>

        {/* USA City OR India Neighborhood Selector */}
        <div className="lg:col-span-2.5 relative">
          <select
            id="vsp-city-area-selector"
            disabled={selectedState === 'All States' || selectedCountry === 'All'}
            value={selectedCountry === 'USA' ? selectedCity : selectedArea}
            onChange={(e) => {
              if (selectedCountry === 'USA') {
                setSelectedCity(e.target.value);
              } else {
                setSelectedArea(e.target.value);
              }
            }}
            className="w-full px-3.5 py-2.5 bg-slate-50 disabled:bg-slate-100 disabled:text-slate-400 border border-slate-200 rounded-xl text-sm focus:outline-none focus:border-indigo-500 focus:bg-white text-slate-800 transition-all"
          >
            <option value={selectedCountry === 'USA' ? 'All Cities' : 'All Areas'}>
              {selectedCountry === 'USA' ? 'All Cities in State' : selectedCountry === 'India' ? 'All Neighborhood Areas' : 'Select Hub first'}
            </option>
            {selectedCountry === 'USA' 
              ? getCities().map((ct) => <option key={ct} value={ct}>{ct}</option>)
              : getAreas().map((ar) => <option key={ar} value={ar}>{ar}</option>)
            }
          </select>
        </div>

        {/* More Filters Toggle */}
        <div className="lg:col-span-1">
          <button
            onClick={() => setShowAdvanced(!showAdvanced)}
            className={`w-full h-full flex items-center justify-center gap-1 px-2.5 py-2.5 rounded-xl border text-xs font-bold transition-all cursor-pointer ${
              showAdvanced
                ? 'bg-slate-100 border-slate-300 text-slate-800'
                : 'bg-white border-slate-200 hover:bg-slate-55 text-slate-600'
            }`}
          >
            <SlidersHorizontal size={14} />
            <span className="lg:hidden">Refine</span>
          </button>
        </div>

      </div>

      {/* Advanced Drawer */}
      {showAdvanced && (
        <div className="pt-5 border-t border-slate-100 space-y-5 animate-fadeIn">
          
          <div className="grid grid-cols-1 md:grid-cols-12 gap-5">
            
            {/* Budget Range Slider */}
            <div className="md:col-span-4 space-y-2">
              <div className="flex justify-between items-center text-xs">
                <label className="font-semibold text-slate-600 flex items-center gap-1">
                  <DollarSign size={13} className="text-emerald-500" />
                  <span>Max Budget / Pricing Cap</span>
                </label>
                <span className="font-mono text-indigo-700 font-bold">
                  {budgetMax === 100000000 
                    ? 'No Upper Limit' 
                    : selectedCountry === 'USA' 
                      ? `$${(budgetMax / 80).toLocaleString()}` 
                      : `₹${budgetMax.toLocaleString()}`
                  }
                </span>
              </div>
              <input
                type="range"
                min={500}
                max={500000}
                step={5000}
                value={budgetMax === 100000000 ? 500000 : budgetMax}
                onChange={(e) => setBudgetMax(Number(e.target.value))}
                className="w-full h-1.5 bg-slate-100 rounded-lg appearance-none cursor-pointer accent-indigo-600 focus:outline-none"
              />
              <div className="flex justify-between text-[10px] text-slate-400 font-mono">
                <span>Min Basic Spot</span>
                <span>Premium Floor Asset</span>
              </div>
            </div>

            {/* Capacity Filter */}
            <div className="md:col-span-4 space-y-2">
              <span className="text-xs font-semibold text-slate-600 block">Required Seating Capacity</span>
              <div className="grid grid-cols-5 gap-1 text-center">
                {[0, 1, 10, 50, 150].map((cap, i, arr) => {
                  const isActive = capacityFilter === cap;
                  let label = 'Any';
                  if (cap === 1) label = '1-10';
                  if (cap === 10) label = '10-50';
                  if (cap === 50) label = '50-150';
                  if (cap === 150) label = '150+';
                  
                  return (
                    <button
                      key={cap}
                      onClick={() => setCapacityFilter(cap)}
                      className={`py-1.5 border rounded-lg text-xs font-semibold transition-all cursor-pointer ${
                        isActive
                          ? 'bg-indigo-50 border-indigo-300 text-indigo-700 font-bold'
                          : 'bg-white border-slate-250 text-slate-600 hover:bg-slate-50'
                      }`}
                    >
                      {label}
                    </button>
                  );
                })}
              </div>
            </div>

            {/* Quality Badges */}
            <div className="md:col-span-4 space-y-2">
              <span className="text-xs font-semibold text-slate-600 block">Listings Standards</span>
              <div className="flex flex-wrap gap-2 pt-1">
                <button
                  onClick={() => setFilterVerifiedOnly(!filterVerifiedOnly)}
                  className={`flex items-center gap-1.5 px-3 py-1.5 rounded-lg text-xs font-medium border cursor-pointer transition-all ${
                    filterVerifiedOnly
                      ? 'bg-emerald-50 border-emerald-200 text-emerald-700'
                      : 'bg-white border-slate-200 text-slate-500 hover:bg-slate-50'
                  }`}
                >
                  <ShieldCheck size={13} className={filterVerifiedOnly ? 'text-emerald-500' : 'text-slate-400'} />
                  <span>Verified Listings Only</span>
                </button>

                <button
                  onClick={() => setFilterFeaturedOnly(!filterFeaturedOnly)}
                  className={`flex items-center gap-1.5 px-3 py-1.5 rounded-lg text-xs font-medium border cursor-pointer transition-all ${
                    filterFeaturedOnly
                      ? 'bg-indigo-50 border-indigo-200 text-indigo-700'
                      : 'bg-white border-slate-200 text-slate-500 hover:bg-slate-50'
                  }`}
                >
                  <Star size={13} className={filterFeaturedOnly ? 'text-indigo-500' : 'text-slate-400'} />
                  <span>Featured Only</span>
                </button>

                <button
                  onClick={() => setFilterPremiumOnly(!filterPremiumOnly)}
                  className={`flex items-center gap-1.5 px-3 py-1.5 rounded-lg text-xs font-medium border cursor-pointer transition-all ${
                    filterPremiumOnly
                      ? 'bg-amber-50 border-amber-200 text-amber-700'
                      : 'bg-white border-slate-200 text-slate-500 hover:bg-slate-50'
                  }`}
                >
                  <Award size={13} className={filterPremiumOnly ? 'text-amber-500' : 'text-slate-400'} />
                  <span>VSP Premium Only</span>
                </button>
              </div>
            </div>

          </div>

          {/* Amenities checklist */}
          <div className="space-y-2">
            <span className="text-xs font-semibold text-slate-600 block">Required Facilities & Amenities</span>
            <div className="grid grid-cols-2 sm:grid-cols-4 md:grid-cols-6 gap-2">
              {AMENITIES_LIST.map((am) => {
                const checked = selectedAmenities.includes(am);
                return (
                  <button
                    key={am}
                    onClick={() => toggleAmenity(am)}
                    className={`px-3 py-2 text-left rounded-lg text-[11px] font-medium border cursor-pointer transition-all truncate ${
                      checked
                        ? 'bg-indigo-50 border-indigo-200 text-indigo-700 font-bold'
                        : 'bg-white border-slate-100 text-slate-600 hover:bg-slate-50'
                    }`}
                  >
                    <span className="mr-1.5 inline-block text-slate-405">{checked ? '✓' : '•'}</span>
                    {am}
                  </button>
                );
              })}
            </div>
          </div>

        </div>
      )}

    </div>
  );
}
