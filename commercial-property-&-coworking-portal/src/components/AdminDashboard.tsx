import React, { useState, useTransition } from 'react';
import { Property, Booking, UserProfile, BookingStatus } from '../types';
import { ShieldAlert, Check, X, ShieldCheck, Users, Sparkles, Building2, TrendingUp, Calendar, RefreshCw, BarChart } from 'lucide-react';

interface AdminDashboardProps {
  properties: Property[];
  bookings: Booking[];
  users: UserProfile[];
  onVerifyProperty: (propertyId: string, verify: boolean) => void;
  onUpdateBookingStatus: (bookingId: string, status: BookingStatus) => void;
  onAddSystemLog?: (log: string) => void;
}

export default function AdminDashboard({
  properties,
  bookings,
  users,
  onVerifyProperty,
  onUpdateBookingStatus
}: AdminDashboardProps) {
  const [isPending, startTransition] = useTransition();
  const [activeTab, setActiveTab] = useState<'verification' | 'bookings' | 'users' | 'reports'>('verification');
  
  // Local notification banner
  const [bannerMsg, setBannerMsg] = useState('');

  // Computations
  const pendingVerificationProperties = properties.filter((p) => !p.isVerified);
  const totalRevenue = bookings
    .filter((b) => b.paymentStatus === 'paid' && b.status !== 'rejected' && b.status !== 'cancelled')
    .reduce((sum, b) => sum + b.totalAmount, 0);

  const activeBookingsCount = bookings.filter((b) => b.status === 'accepted' || b.status === 'pending').length;
  const completedBookingsCount = bookings.filter((b) => b.status === 'accepted' && new Date(b.date) < new Date()).length;
  const cancelledBookingsCount = bookings.filter((b) => b.status === 'cancelled').length;

  const showBanner = (msg: string) => {
    setBannerMsg(msg);
    setTimeout(() => setBannerMsg(''), 4000);
  };

  const verifyAction = (propId: string, approve: boolean) => {
    startTransition(() => {
      onVerifyProperty(propId, approve);
      showBanner(approve ? 'Property listed has been successfully verified & published!' : 'Property proposal rejected.');
    });
  };

  return (
    <div id="admin-dashboard-container" className="space-y-6">
      {/* Platform banner notification */}
      {bannerMsg && (
        <div className="bg-rose-50 border border-rose-200 text-rose-800 text-xs px-4 py-3 rounded-xl flex items-center gap-2 animate-fadeIn shadow-xs font-semibold">
          <ShieldAlert size={15} />
          <span>{bannerMsg}</span>
        </div>
      )}

      {/* Admin KPI blocks */}
      <div className="grid grid-cols-1 sm:grid-cols-4 gap-4">
        <div className="bg-slate-900 text-white rounded-2xl p-4.5 shadow-xs flex items-center justify-between">
          <div className="space-y-1">
            <span className="text-[10px] text-slate-400 font-bold uppercase tracking-wider block">Gross System Volume</span>
            <span className="text-xl font-bold font-mono text-emerald-400">₹{totalRevenue.toLocaleString()}</span>
          </div>
          <div className="h-10 w-10 rounded-lg bg-slate-800 flex items-center justify-center text-emerald-400">
            <TrendingUp size={18} />
          </div>
        </div>

        <div className="bg-white rounded-2xl border border-slate-100 p-4.5 shadow-xs flex items-center justify-between">
          <div className="space-y-1">
            <span className="text-[10px] text-slate-400 font-bold uppercase tracking-wider block">Lease Registry Verified</span>
            <span className="text-xl font-bold text-slate-800">{properties.filter((p) => p.isVerified).length} / {properties.length} Assets</span>
          </div>
          <div className="h-10 w-10 rounded-lg bg-slate-50 flex items-center justify-center text-slate-700">
            <Building2 size={18} />
          </div>
        </div>

        <div className="bg-white rounded-2xl border border-slate-100 p-4.5 shadow-xs flex items-center justify-between">
          <div className="space-y-1">
            <span className="text-[10px] text-slate-400 font-bold uppercase tracking-wider block">Verification Queue</span>
            <span className={`text-xl font-bold ${pendingVerificationProperties.length > 0 ? 'text-amber-600' : 'text-slate-500'}`}>
              {pendingVerificationProperties.length} Pending
            </span>
          </div>
          <div className="h-10 w-10 rounded-lg bg-amber-50 flex items-center justify-center text-amber-600">
            <ShieldCheck size={18} />
          </div>
        </div>

        <div className="bg-white rounded-2xl border border-slate-100 p-4.5 shadow-xs flex items-center justify-between">
          <div className="space-y-1">
            <span className="text-[10px] text-slate-400 font-bold uppercase tracking-wider block">Leads Registered</span>
            <span className="text-xl font-bold text-slate-800">{users.length} Ecosystem users</span>
          </div>
          <div className="h-10 w-10 rounded-lg bg-slate-50 flex items-center justify-center text-slate-750">
            <Users size={18} />
          </div>
        </div>
      </div>

      {/* Tabs */}
      <div className="flex gap-1.5 border-b pb-1.5 overflow-x-auto">
        {[
          { key: 'verification', label: 'Property Verifications', count: pendingVerificationProperties.length },
          { key: 'bookings', label: 'Monitor Bookings', count: bookings.length },
          { key: 'users', label: 'Manage Pool Users', count: users.length },
          { key: 'reports', label: 'Reports & Analytics', count: null }
        ].map((tab) => (
          <button
            id={`admin-tab-${tab.key}`}
            key={tab.key}
            onClick={() => setActiveTab(tab.key as any)}
            className={`px-4 py-2 rounded-xl text-xs font-semibold cursor-pointer transition-all ${
              activeTab === tab.key
                ? 'bg-rose-600 text-white shadow-xs'
                : 'bg-white hover:bg-slate-50 text-slate-600'
            }`}
          >
            <span>{tab.label}</span>
            {tab.count !== null && (
              <span className={`ml-1.5 px-1.5 py-0.5 rounded-full text-[10px] ${
                activeTab === tab.key ? 'bg-rose-800 text-white' : 'bg-slate-100 text-slate-500'
              }`}>
                {tab.count}
              </span>
            )}
          </button>
        ))}
      </div>

      {/* TAB PANES */}

      {/* 1. Property Verification */}
      {activeTab === 'verification' && (
        <div id="verify-tab-pane" className="space-y-4">
          <div className="border-b border-slate-100 pb-3 mb-1">
            <h3 className="text-sm font-semibold text-slate-800">New Listings Awaiting Legal Verification</h3>
            <p className="text-[11px] text-slate-500">Inspect occupancy licenses, official deeds, and fire safety certs before public launch.</p>
          </div>

          {pendingVerificationProperties.length === 0 ? (
            <div className="bg-slate-50 border border-slate-200 rounded-2xl p-8 text-center text-xs text-slate-500 max-w-sm mx-auto">
              ✨ Verification queue is cleared! All commercial properties are online.
            </div>
          ) : (
            <div className="grid grid-cols-1 md:grid-cols-2 gap-5 animate-fadeIn">
              {pendingVerificationProperties.map((p) => (
                <div key={p.id} className="bg-white rounded-2xl border border-slate-200 p-5 space-y-4 shadow-xs">
                  <div className="flex gap-4.5">
                    <img src={p.image} alt={p.name} className="h-16 w-16 rounded-xl object-cover" referrerPolicy="no-referrer" />
                    <div>
                      <h4 className="font-bold text-slate-800 text-xs lines-1">{p.name}</h4>
                      <p className="text-[11px] text-slate-400">{p.address}, {p.city}</p>
                      <p className="text-[10px] text-slate-400 font-semibold mt-0.5">Contact: {p.ownerName} ({p.ownerPhone})</p>
                    </div>
                  </div>

                  {/* Documents to verify */}
                  <div className="bg-slate-50 border rounded-xl p-3 space-y-2 text-[10px] text-slate-600">
                    <span className="font-bold block text-slate-500 uppercase tracking-wider">Submitted Legal Documents</span>
                    <div className="grid grid-cols-3 gap-2">
                      <div className="bg-white border rounded p-1.5 font-mono text-center">
                        <span className="block text-[12px]">📜</span>
                        <span className="text-[8px] font-bold text-indigo-700">Deed.pdf</span>
                      </div>
                      <div className="bg-white border rounded p-1.5 font-mono text-center">
                        <span className="block text-[12px]">🪪</span>
                        <span className="text-[8px] font-bold text-indigo-700">License.pdf</span>
                      </div>
                      <div className="bg-white border rounded p-1.5 font-mono text-center">
                        <span className="block text-[12px]">🔥</span>
                        <span className="text-[8px] font-bold text-indigo-700">NOC-FIRE.pdf</span>
                      </div>
                    </div>
                  </div>

                  {/* Approve / Deny Action Triggers */}
                  <div className="flex justify-end gap-2.5 pt-1">
                    <button
                      id={`deny-prop-${p.id}`}
                      onClick={() => verifyAction(p.id, false)}
                      disabled={isPending}
                      className="px-3.5 py-1.5 rounded-lg border text-rose-600 hover:bg-rose-50 text-xs font-semibold cursor-pointer"
                    >
                      Reject Listing
                    </button>
                    <button
                      id={`approve-prop-${p.id}`}
                      onClick={() => verifyAction(p.id, true)}
                      disabled={isPending}
                      className="flex items-center gap-1 bg-emerald-600 hover:bg-emerald-700 text-white px-4 py-1.5 rounded-lg text-xs font-semibold cursor-pointer"
                    >
                      <Check size={13} />
                      <span>Approve Documents</span>
                    </button>
                  </div>
                </div>
              ))}
            </div>
          )}
        </div>
      )}

      {/* 2. Monitor Bookings list */}
      {activeTab === 'bookings' && (
        <div id="bookings-tab-pane" className="space-y-4">
          <div className="flex justify-between items-center border-b border-slate-100 pb-3 mb-1">
            <div>
              <h3 className="text-sm font-semibold text-slate-800">Global Bookings ledger & Compliance</h3>
              <p className="text-[11px] text-slate-500">Track structural parameters of active, completed, or cancelled tenant agreements.</p>
            </div>
            
            <div className="flex gap-2 text-[10px] text-slate-400 font-mono">
              <span>● {activeBookingsCount} Active</span>
              <span>• {completedBookingsCount} Completed</span>
              <span>• {cancelledBookingsCount} Cancelled</span>
            </div>
          </div>

          <div className="bg-white border border-slate-200 rounded-2xl overflow-hidden shadow-xs text-xs">
            <table className="w-full text-left border-collapse">
              <thead>
                <tr className="bg-slate-50 text-slate-500 font-semibold border-b border-slate-200">
                  <th className="p-3">Booking ID</th>
                  <th className="p-3">Property Space</th>
                  <th className="p-3">Tenant Info</th>
                  <th className="p-3">Target Date / Period</th>
                  <th className="p-3">Contract Value</th>
                  <th className="p-3 text-right">Approval Status</th>
                </tr>
              </thead>
              <tbody>
                {bookings.map((b) => (
                  <tr key={b.id} className="border-b last:border-0 hover:bg-slate-50 text-slate-700">
                    <td className="p-3 font-mono font-bold text-slate-900">{b.id}</td>
                    <td className="p-3">
                      <div>
                        <p className="font-semibold text-slate-800">{b.propertyName}</p>
                        <p className="text-[10px] text-slate-400">{b.propertyAddress}</p>
                      </div>
                    </td>
                    <td className="p-3 font-medium">
                      <p className="text-slate-800">{b.userName}</p>
                      <p className="text-[10px] text-slate-400">{b.userPhone}</p>
                    </td>
                    <td className="p-3">
                      <p className="text-slate-800 font-medium">{b.date}</p>
                      <p className="text-[10px] text-slate-400 capitalize">{b.timeSlot} ({b.duration})</p>
                    </td>
                    <td className="p-3 font-mono font-bold text-slate-900">₹{b.totalAmount.toLocaleString()}</td>
                    <td className="p-3 text-right">
                      <span className={`px-2 py-0.5 rounded text-[9px] uppercase font-bold tracking-wide ${
                        b.status === 'accepted' ? 'bg-emerald-50 text-emerald-700 border border-emerald-100' :
                        b.status === 'pending' ? 'bg-amber-50 text-amber-700 border border-amber-100' :
                        b.status === 'rejected' ? 'bg-rose-50 text-rose-700 border border-rose-100' :
                        'bg-slate-100 text-slate-600'
                      }`}>
                        {b.status}
                      </span>
                    </td>
                  </tr>
                ))}
              </tbody>
            </table>
          </div>
        </div>
      )}

      {/* 3. Manage Pool Users */}
      {activeTab === 'users' && (
        <div id="users-tab-pane" className="space-y-4">
          <div className="border-b pb-3 mb-1">
            <h3 className="text-sm font-semibold text-slate-800">Registry of Ecosystem Participants</h3>
            <p className="text-[11px] text-slate-500">Review commercial owners, agency brokers, and enterprise tenants.</p>
          </div>

          <div className="grid grid-cols-1 sm:grid-cols-3 gap-4">
            {users.map((usr) => (
              <div key={usr.id} className="bg-white rounded-xl border border-slate-200 p-4.5 space-y-3.5 shadow-xs">
                <div className="flex items-center gap-3">
                  <div className="h-10 w-10 bg-rose-50 border border-rose-100 text-rose-600 font-bold rounded-full flex items-center justify-center text-sm">
                    {usr.name[0]}
                  </div>
                  <div>
                    <h4 className="font-bold text-slate-800 text-xs">{usr.name}</h4>
                    <span className="text-[9px] uppercase font-bold text-rose-700 bg-rose-50 px-2 py-0.5 rounded-sm">
                      {usr.role.toUpperCase()}
                    </span>
                  </div>
                </div>

                <div className="text-[11px] space-y-1 text-slate-600">
                  <p>Email: {usr.email}</p>
                  <p>Phone: {usr.phone}</p>
                  {usr.company && <p>Business: {usr.company}</p>}
                </div>

                <div className="flex gap-1.5 justify-end pt-1">
                  <button
                    id={`suspend-user-${usr.id}`}
                    onClick={() => showBanner(`User account ${usr.name} suspended from database.`)}
                    className="text-[10px] text-rose-600 border border-rose-100 hover:bg-rose-50 rounded px-2.5 py-1 font-semibold"
                  >
                    Suspend Access
                  </button>
                  <button
                    id={`verify-user-${usr.id}`}
                    onClick={() => showBanner(`User account ${usr.name} marked as VIP verify role.`)}
                    className="text-[10px] text-emerald-700 bg-emerald-50 hover:bg-emerald-100 rounded px-2.5 py-1 font-semibold"
                  >
                    VIP Certify
                  </button>
                </div>
              </div>
            ))}
          </div>
        </div>
      )}

      {/* 4. Reports & Analytics */}
      {activeTab === 'reports' && (
        <div id="reports-tab-pane" className="space-y-6">
          <div className="border-b pb-3 mb-1">
            <h3 className="text-sm font-semibold text-slate-800">Enterprise Reports & Analytics Engine</h3>
            <p className="text-[11px] text-slate-500">Live platform performance ratios, occupancy indices, and asset yields.</p>
          </div>

          <div className="grid grid-cols-1 md:grid-cols-2 gap-6">
            {/* Visual SVG Bar Chart for Space Segment Demands */}
            <div className="bg-white border rounded-2xl p-5 space-y-4 shadow-xs">
              <h4 className="text-xs font-bold text-slate-700 uppercase tracking-wider">Property Segment demand Volume</h4>
              
              <div className="bg-slate-50 p-4 rounded-xl border space-y-3.5">
                {[
                  { label: 'Coworking Spaces', percentage: 85, value: '₹4.5L generated', color: '#4f46e5' },
                  { label: 'Meeting Rooms', percentage: 65, value: '₹1.8L generated', color: '#f59e0b' },
                  { label: 'Conference Halls', percentage: 40, value: '₹1.0L generated', color: '#10b981' },
                  { label: 'Rent Commercial Office', percentage: 30, value: '₹3.5L generated', color: '#ef4444' }
                ].map((bar, i) => (
                  <div key={i} className="space-y-1.5 text-xs">
                    <div className="flex justify-between font-semibold">
                      <span className="text-slate-700">{bar.label}</span>
                      <span className="text-slate-500 font-mono text-[11px]">{bar.value} ({bar.percentage}%)</span>
                    </div>
                    {/* SVG progress line */}
                    <div className="w-full bg-slate-200 h-2.5 rounded-full overflow-hidden">
                      <div 
                        className="h-full rounded-full transition-all duration-500"
                        style={{ width: `${bar.percentage}%`, backgroundColor: bar.color }}
                      />
                    </div>
                  </div>
                ))}
              </div>
            </div>

            {/* Platform occupancy index analysis */}
            <div className="bg-white border rounded-2xl p-5 space-y-4 shadow-xs flex flex-col justify-between">
              <div>
                <h4 className="text-xs font-bold text-slate-700 uppercase tracking-wider">Live Platform Occupancy index</h4>
                <p className="text-[11px] text-slate-400 mt-1">Calculated ratio of allocated seats vs. unleased space profiles.</p>
              </div>

              {/* Pie representation using elegant concentric rings */}
              <div className="flex items-center gap-6 py-2 bg-slate-50 p-4 rounded-xl border">
                <div className="relative h-24 w-24 flex items-center justify-center shrink-0">
                  <svg className="h-full w-full transform -rotate-90" viewBox="0 0 36 36">
                    <path
                      className="text-slate-200"
                      strokeWidth="3.5"
                      stroke="currentColor"
                      fill="none"
                      d="M18 2.0845 a 15.9155 15.9155 0 0 1 0 31.831 a 15.9155 15.9155 0 0 1 0 -31.831"
                    />
                    <path
                      className="text-rose-600"
                      strokeWidth="3.5"
                      strokeDasharray="74, 100"
                      strokeLinecap="round"
                      stroke="currentColor"
                      fill="none"
                      d="M18 2.0845 a 15.9155 15.9155 0 0 1 0 31.831 a 15.9155 15.9155 0 0 1 0 -31.831"
                    />
                  </svg>
                  <span className="absolute font-bold text-[14px] text-rose-700 font-mono">74%</span>
                </div>

                <div className="text-xs space-y-2">
                  <div className="flex items-center gap-1.5 font-semibold text-slate-700">
                    <span className="h-2.5 w-2.5 bg-rose-600 rounded-xs" />
                    <span>74% Occupancies Commited</span>
                  </div>
                  <div className="flex items-center gap-1.5 font-semibold text-slate-400">
                    <span className="h-2.5 w-2.5 bg-slate-200 rounded-xs" />
                    <span>26% Space Available Pool</span>
                  </div>
                  <p className="text-[10px] text-slate-500 italic">Excellent rental yield trajectory.</p>
                </div>
              </div>

              <button
                id="generate-system-report-btn"
                onClick={() => showBanner('System report compiled successfully! Exporting XLS report to downloads.')}
                className="w-full flex items-center justify-center gap-1.5 bg-slate-900 hover:bg-slate-800 text-white py-2 px-4 rounded-xl text-xs font-semibold select-none cursor-pointer"
              >
                <Sparkles size={13} />
                <span>Generate Audit Revenue Report</span>
              </button>
            </div>
          </div>
        </div>
      )}
    </div>
  );
}
