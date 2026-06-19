import React from 'react';
import { UserProfile } from '../types';
import { User, Shield, RefreshCw } from 'lucide-react';

interface RoleSwitcherProps {
  currentProfile: UserProfile;
  onChangeRole: (role: 'Super Admin' | 'User') => void;
}

export default function RoleSwitcher({ currentProfile, onChangeRole }: RoleSwitcherProps) {
  return (
    <div className="bg-slate-950 text-slate-100 border-b border-indigo-950/40 shadow-md">
      <div className="max-w-7xl mx-auto px-4 py-2 sm:px-6 lg:px-8 flex flex-col sm:flex-row items-center justify-between gap-3 text-xs">
        <div className="flex items-center gap-2 font-medium tracking-tight">
          <span className="inline-flex h-2.5 w-2.5 rounded-full bg-indigo-400 animate-pulse"></span>
          <span className="text-indigo-200">VSP Coworking Hub Studio</span>
          <span className="text-indigo-300 px-1 bg-indigo-950/80 rounded border border-indigo-800/40 text-[10px]">
            Mode: Fully Integrated Simulation
          </span>
        </div>
        
        <div className="flex items-center gap-2 flex-wrap">
          <span className="text-slate-400 mr-1 hidden md:inline">Quick Role Switcher:</span>
          
          <button
            id="role-user-btn"
            onClick={() => onChangeRole('User')}
            className={`flex items-center gap-1.5 px-3 py-1.5 rounded-full font-medium transition-all ${
              currentProfile.role === 'User'
                ? 'bg-indigo-600 text-white shadow-sm ring-1 ring-indigo-400'
                : 'bg-slate-905 hover:bg-slate-800 text-slate-300'
            }`}
          >
            <User size={13} />
            User Console
          </button>

          <button
            id="role-admin-btn"
            onClick={() => onChangeRole('Super Admin')}
            className={`flex items-center gap-1.5 px-3 py-1.5 rounded-full font-medium transition-all ${
              currentProfile.role === 'Super Admin'
                ? 'bg-rose-600 text-white shadow-sm ring-1 ring-rose-400'
                : 'bg-slate-905 hover:bg-slate-800 text-slate-300'
            }`}
          >
            <Shield size={13} />
            Super Admin Panel
          </button>
        </div>

        <div className="flex items-center gap-2 text-slate-400">
          <span className="font-mono text-[11px] bg-slate-900 px-2.5 py-1 rounded border border-slate-800 text-indigo-300">
            Active: {currentProfile.name} ({currentProfile.role})
          </span>
        </div>
      </div>
    </div>
  );
}
