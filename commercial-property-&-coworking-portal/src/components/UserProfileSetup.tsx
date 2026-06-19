import React, { useState } from 'react';
import { UserProfile } from '../types';
import { User, Phone, Mail, Building2, Save, CheckCircle } from 'lucide-react';

interface UserProfileSetupProps {
  currentProfile: UserProfile;
  onUpdateProfile: (updated: UserProfile) => void;
}

export default function UserProfileSetup({ currentProfile, onUpdateProfile }: UserProfileSetupProps) {
  const [name, setName] = useState(currentProfile.name);
  const [email, setEmail] = useState(currentProfile.email);
  const [phone, setPhone] = useState(currentProfile.phone);
  const [company, setCompany] = useState(currentProfile.company || '');
  const [saved, setSaved] = useState(false);

  const handleSubmit = (e: React.FormEvent) => {
    e.preventDefault();
    onUpdateProfile({
      ...currentProfile,
      name,
      email,
      phone,
      company,
      isProfileComplete: true
    } as any);
    setSaved(true);
    setTimeout(() => setSaved(false), 3000);
  };

  return (
    <div id="user-profile-card" className="bg-white rounded-2xl border border-slate-100 shadow-sm p-6 max-w-2xl mx-auto">
      <div className="flex items-center gap-4 border-b border-slate-100 pb-5 mb-5">
        <div className="h-14 w-14 rounded-full bg-indigo-50 border border-indigo-150 flex items-center justify-center text-indigo-600 font-semibold text-lg">
          {name.charAt(0).toUpperCase()}
        </div>
        <div>
          <h2 className="font-sans font-semibold text-lg text-slate-900">Step 1: Setup Workspace Profile</h2>
          <p className="text-xs text-slate-500">Provide representative details to auto-populate legal rental invoices and QR receipts.</p>
        </div>
      </div>

      <form onSubmit={handleSubmit} className="space-y-4">
        <div className="grid grid-cols-1 md:grid-cols-2 gap-4">
          <div>
            <label className="block text-xs font-semibold text-slate-700 label mb-1.5" htmlFor="p-name">Full Legal Name</label>
            <div className="relative">
              <span className="absolute left-3.5 top-3.5 text-slate-400">
                <User size={16} />
              </span>
              <input
                id="p-name"
                type="text"
                value={name}
                onChange={(e) => setName(e.target.value)}
                required
                className="w-full pl-10 pr-4 py-2.5 bg-slate-50 border border-slate-200 rounded-xl text-sm focus:outline-none focus:border-indigo-500 focus:bg-white transition-all text-slate-800"
                placeholder="E.g. Kunal Shah"
              />
            </div>
          </div>

          <div>
            <label className="block text-xs font-semibold text-slate-700 label mb-1.5" htmlFor="p-phone">Mobile Contact Number</label>
            <div className="relative">
              <span className="absolute left-3.5 top-3.5 text-slate-400">
                <Phone size={16} />
              </span>
              <input
                id="p-phone"
                type="tel"
                value={phone}
                onChange={(e) => setPhone(e.target.value)}
                required
                className="w-full pl-10 pr-4 py-2.5 bg-slate-50 border border-slate-200 rounded-xl text-sm focus:outline-none focus:border-indigo-500 focus:bg-white transition-all text-slate-800"
                placeholder="E.g. +91 99887 76655"
              />
            </div>
          </div>
        </div>

        <div className="grid grid-cols-1 md:grid-cols-2 gap-4">
          <div>
            <label className="block text-xs font-semibold text-slate-700 label mb-1.5" htmlFor="p-email">Work Email Address</label>
            <div className="relative">
              <span className="absolute left-3.5 top-3.5 text-slate-400">
                <Mail size={16} />
              </span>
              <input
                id="p-email"
                type="email"
                value={email}
                onChange={(e) => setEmail(e.target.value)}
                required
                className="w-full pl-10 pr-4 py-2.5 bg-slate-50 border border-slate-200 rounded-xl text-sm focus:outline-none focus:border-indigo-500 focus:bg-white transition-all text-slate-800"
                placeholder="E.g. ceo@credstory.com"
              />
            </div>
          </div>

          <div>
            <label className="block text-xs font-semibold text-slate-700 label mb-1.5" htmlFor="p-company">Company Name (Optional)</label>
            <div className="relative">
              <span className="absolute left-3.5 top-3.5 text-slate-400">
                <Building2 size={16} />
              </span>
              <input
                id="p-company"
                type="text"
                value={company}
                onChange={(e) => setCompany(e.target.value)}
                className="w-full pl-10 pr-4 py-2.5 bg-slate-50 border border-slate-200 rounded-xl text-sm focus:outline-none focus:border-indigo-500 focus:bg-white transition-all text-slate-800"
                placeholder="E.g. CRED Story Ltd"
              />
            </div>
          </div>
        </div>

        <div className="flex items-center justify-between pt-2">
          <div className="flex items-center text-xs text-slate-500">
            {currentProfile.role === 'User' ? (
              <span>Logged in with Google Credentials</span>
            ) : (
              <span>Admin Profile Synchronization</span>
            )}
          </div>
          
          <button
            id="save-profile-btn"
            type="submit"
            className="flex items-center gap-1.5 bg-indigo-600 hover:bg-indigo-700 text-white px-5 py-2.5 rounded-xl font-medium text-sm transition-all shadow-sm cursor-pointer"
          >
            {saved ? (
              <>
                <CheckCircle size={15} />
                Profile Synchronized
              </>
            ) : (
              <>
                <Save size={15} />
                Save profile & Continue
              </>
            )}
          </button>
        </div>
      </form>
    </div>
  );
}
