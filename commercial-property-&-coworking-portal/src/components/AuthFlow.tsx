import React, { useState, useEffect } from 'react';
import { UserProfile } from '../types';
import { 
  Building2, Sparkles, MapPin, ShieldCheck, ArrowRight, CornerRightDown, 
  Smartphone, Mail, Lock, CheckCircle, Apple, Chrome, Globe, HelpCircle, ArrowLeft, Image as ImageIcon
} from 'lucide-react';

interface AuthFlowProps {
  onCompleteAuth: (user: UserProfile) => void;
}

export default function AuthFlow({ onCompleteAuth }: AuthFlowProps) {
  // auth stage: 'splash' | 'onboarding' | 'auth_choice' | 'register' | 'otp' | 'profile_complete'
  const [stage, setStage] = useState<'splash' | 'onboarding' | 'auth_choice' | 'register' | 'otp' | 'profile_complete'>('splash');
  const [onboardingIndex, setOnboardingIndex] = useState(0);

  // Form Fields
  const [firstName, setFirstName] = useState('Kunal');
  const [lastName, setLastName] = useState('Shah');
  const [mobileNumber, setMobileNumber] = useState('+91 99887 76655');
  const [email, setEmail] = useState('kunal@credstory.com');
  const [password, setPassword] = useState('secret123');
  const [confirmPassword, setConfirmPassword] = useState('secret123');
  const [country, setCountry] = useState('India');
  const [city, setCity] = useState('Hyderabad');
  const [companyName, setCompanyName] = useState('CRED Story Ltd');
  const [profileImage, setProfileImage] = useState<string>('https://images.unsplash.com/photo-1534528741775-53994a69daeb?auto=format&fit=crop&w=150&h=150&q=80');
  const [acceptTerms, setAcceptTerms] = useState(true);

  // OTP field
  const [otpCode, setOtpCode] = useState(['', '', '', '']);
  const [otpTimer, setOtpTimer] = useState(59);

  // Automated Splash transit (or manual trigger)
  useEffect(() => {
    if (stage === 'splash') {
      const timer = setTimeout(() => {
        setStage('onboarding');
      }, 2500);
      return () => clearTimeout(timer);
    }
  }, [stage]);

  // Countdown timer for OTP Verification
  useEffect(() => {
    if (stage === 'otp' && otpTimer > 0) {
      const timer = setTimeout(() => setOtpTimer(otpTimer - 1), 1000);
      return () => clearTimeout(timer);
    }
  }, [stage, otpTimer]);

  const onboardingSlides = [
    {
      title: 'Premium Private Desks & Team Cabins',
      desc: 'Unlock ultra high-speed corporate fiber lines, executive meeting tables, ergonomic seating, and continuous power channels.',
      image: 'https://images.unsplash.com/photo-1497366216548-37526070297c?auto=format&fit=crop&w=700&q=80',
      badge: 'Bespoke Executive'
    },
    {
      title: 'Fractional Rental Cycle Management',
      desc: 'Seamlessly schedule work intervals on a hourly, daily, weekly, or monthly duration basis. No hidden broker overheads.',
      image: 'https://images.unsplash.com/photo-1556761175-4b46a572b786?auto=format&fit=crop&w=700&q=80',
      badge: 'Unmatched Versatility'
    },
    {
      title: 'Legally Screened Audit Workflows',
      desc: 'List properties for complete sales or lease. Super Admin validation safeguards transactions, generating verified compliance logs.',
      image: 'https://images.unsplash.com/photo-1486406146926-c627a92ad1ab?auto=format&fit=crop&w=700&q=80',
      badge: 'Verified Regulatory Security'
    }
  ];

  const handleNextOnboarding = () => {
    if (onboardingIndex < onboardingSlides.length - 1) {
      setOnboardingIndex(onboardingIndex + 1);
    } else {
      setStage('auth_choice');
    }
  };

  const handleSkipOnboarding = () => {
    setStage('auth_choice');
  };

  const handleRegisterSubmit = (e: React.FormEvent) => {
    e.preventDefault();
    if (!firstName || !lastName || !email || !mobileNumber) {
      alert('Kindly fill in the vital fields.');
      return;
    }
    if (password !== confirmPassword) {
      alert('Passwords do not match.');
      return;
    }
    if (!acceptTerms) {
      alert('Kindly accept the licensing terms and provisions to proceed.');
      return;
    }

    // Trigger OTP stage
    setStage('otp');
    setOtpTimer(59);
  };

  // Quick preset logins (for fluid app simulation)
  const handleSocialLogin = (provider: 'Google' | 'Apple') => {
    // Generates a mock logged-in Profile immediately
    const mockUser: UserProfile = {
      id: `usr-${Date.now()}`,
      firstName: provider === 'Google' ? 'Kunal' : 'Aditya',
      lastName: provider === 'Google' ? 'Shah' : 'Vikram',
      name: provider === 'Google' ? 'Kunal Shah' : 'Aditya Vikram',
      email: provider === 'Google' ? 'kunal@credstory.com' : 'aditya.v@appleid.com',
      phone: '+91 99887 76655',
      role: 'User',
      company: 'CRED Story Ltd',
      avatar: 'https://images.unsplash.com/photo-1535713875002-d1d0cf377fde?auto=format&fit=crop&w=150&h=150&q=80',
      country: 'India',
      city: 'Hyderabad',
      createdAt: new Date().toISOString().split('T')[0],
      subscriptionPlan: 'Free',
      subscriptionExpires: 'Permanent'
    };
    
    setStage('profile_complete');
    setTimeout(() => {
      onCompleteAuth(mockUser);
    }, 1200);
  };

  const handleOtpConfirm = () => {
    // Generate authorized profile
    const registeredUser: UserProfile = {
      id: `usr-reg-${Date.now()}`,
      firstName,
      lastName,
      name: `${firstName} ${lastName}`,
      email,
      phone: mobileNumber,
      role: 'User',
      company: companyName,
      avatar: profileImage,
      country,
      city,
      createdAt: new Date().toISOString().split('T')[0],
      subscriptionPlan: 'Free',
      subscriptionExpires: 'Permanent'
    };

    setStage('profile_complete');
    setTimeout(() => {
      onCompleteAuth(registeredUser);
    }, 1500);
  };

  return (
    <div className="min-h-screen bg-slate-900 flex items-center justify-center p-4 relative overflow-hidden font-sans">
      
      {/* Absolute graphic circles */}
      <div className="absolute top-0 left-0 w-96 h-96 bg-indigo-600/10 rounded-full blur-3xl -translate-y-1/2 -translate-x-1/2" />
      <div className="absolute bottom-0 right-0 w-96 h-96 bg-indigo-500/10 rounded-full blur-3xl translate-y-1/2 translate-x-1/2" />

      {/* ================= 1. SPLASH SCREEN STAGE ================= */}
      {stage === 'splash' && (
        <div id="splash-stage" className="text-center space-y-6 max-w-sm animate-zoomIn">
          <div className="inline-flex h-20 w-20 rounded-3xl bg-gradient-to-tr from-indigo-550 to-indigo-600 text-white items-center justify-center shadow-xl shadow-indigo-500/25 border border-indigo-400/30">
            <Building2 size={40} className="animate-pulse" />
          </div>
          
          <div className="space-y-2">
            <h1 className="text-3xl font-extrabold text-white tracking-tight">
              VSP <span className="text-indigo-400">COWORK</span>
            </h1>
            <p className="text-slate-400 text-xs uppercase tracking-widest font-mono font-medium">
              Enterprise Real Estate Suite
            </p>
          </div>

          <div className="flex items-center justify-center gap-2 pt-8">
            <span className="h-2 w-2 rounded-full bg-indigo-500 animate-ping"></span>
            <p className="text-[11px] text-slate-500 font-mono">Initializing System Core...</p>
          </div>
        </div>
      )}

      {/* ================= 2. ONBOARDING SLIDES STAGE ================= */}
      {stage === 'onboarding' && (
        <div id="onboarding-stage" className="bg-slate-950 border border-slate-800 rounded-3xl max-w-lg w-full overflow-hidden shadow-2xl animate-fadeIn flex flex-col">
          
          {/* Header Progress Indicators */}
          <div className="flex justify-between items-center px-6 py-4 border-b border-slate-900">
            <div className="flex gap-1">
              {onboardingSlides.map((_, i) => (
                <span 
                  key={i} 
                  className={`h-1.5 rounded-full transition-all ${
                    i === onboardingIndex ? 'w-6 bg-indigo-505' : 'w-2 bg-slate-800'
                  }`} 
                />
              ))}
            </div>
            
            <button
              onClick={handleSkipOnboarding}
              className="text-xs text-slate-400 hover:text-white font-semibold transition-colors"
            >
              Skip Intro
            </button>
          </div>

          {/* Core Body Container */}
          <div className="p-6 space-y-6 flex-1 flex flex-col justify-between">
            <div className="space-y-4">
              <div className="h-48 rounded-2xl overflow-hidden bg-slate-900 relative">
                <img 
                  src={onboardingSlides[onboardingIndex].image} 
                  alt={onboardingSlides[onboardingIndex].title}
                  className="w-full h-full object-cover transition-transform duration-500 hover:scale-105"
                  referrerPolicy="no-referrer"
                />
                <span className="absolute top-3 left-3 bg-indigo-600/90 backdrop-blur-xs text-[9px] font-extrabold uppercase font-mono tracking-wider text-white px-2 py-0.5 rounded-sm">
                  {onboardingSlides[onboardingIndex].badge}
                </span>
              </div>

              <div className="space-y-2">
                <h2 className="text-xl font-bold text-white tracking-tight text-slate-100">
                  {onboardingSlides[onboardingIndex].title}
                </h2>
                <p className="text-xs text-slate-400 leading-relaxed font-sans">
                  {onboardingSlides[onboardingIndex].desc}
                </p>
              </div>
            </div>

            {/* CTA action footer */}
            <div className="pt-4 flex justify-between items-center">
              <span className="text-[10px] uppercase font-bold text-slate-500 font-mono">
                Slide {onboardingIndex + 1} of 3
              </span>
              
              <button
                onClick={handleNextOnboarding}
                className="inline-flex items-center gap-1.5 px-4.5 py-2 bg-indigo-605 hover:bg-indigo-600 text-white text-xs font-bold rounded-xl transition-all shadow-md cursor-pointer"
              >
                <span>{onboardingIndex === onboardingSlides.length - 1 ? 'Start Onboarding' : 'Continue'}</span>
                <ArrowRight size={13} />
              </button>
            </div>
          </div>

        </div>
      )}

      {/* ================= 3. AUTH CHOICE STAGE ================= */}
      {stage === 'auth_choice' && (
        <div id="auth-choice-stage" className="bg-slate-950 border border-slate-800 rounded-3xl max-w-sm w-full p-6 space-y-6 shadow-2xl animate-scaleIn">
          
          <div className="text-center space-y-2">
            <span className="inline-flex px-2.5 py-0.5 bg-indigo-950/60 border border-indigo-800/40 text-[10px] text-indigo-400 font-extrabold rounded-full font-mono">
              SECURE AUTHORIZATION
            </span>
            <h2 className="text-xl font-bold text-white">VSP Global Portal Login</h2>
            <p className="text-xs text-slate-400">Access verified coworking and property listings.</p>
          </div>

          <div className="space-y-3">
            
            {/* Quick Demo logins */}
            <button
              onClick={() => handleSocialLogin('Google')}
              className="w-full flex items-center justify-center gap-2 bg-slate-900 hover:bg-slate-850 text-white rounded-xl py-2.5 px-4 text-xs font-semibold cursor-pointer border border-slate-800 transition-colors"
            >
              <Chrome size={14} className="text-red-400" />
              <span>Sign In with Google ID</span>
            </button>

            <button
              onClick={() => handleSocialLogin('Apple')}
              className="w-full flex items-center justify-center gap-2 bg-slate-900 hover:bg-slate-850 text-white rounded-xl py-2.5 px-4 text-xs font-semibold cursor-pointer border border-slate-800 transition-colors"
            >
              <Apple size={14} className="text-indigo-200" />
              <span>Apple Secure Keychain</span>
            </button>

            <div className="relative my-4 flex py-1.5 items-center">
              <div className="flex-grow border-t border-slate-850"></div>
              <span className="flex-shrink mx-3 text-[9px] text-slate-500 uppercase font-mono tracking-widest">Or Register Email</span>
              <div className="flex-grow border-t border-slate-850"></div>
            </div>

            {/* OTP login trigger */}
            <button
              onClick={() => setStage('register')}
              className="w-full flex items-center justify-center gap-2 bg-indigo-600 hover:bg-indigo-700 text-white rounded-xl py-2.5 px-4 text-xs font-bold cursor-pointer transition-transform active:scale-95 shadow-lg shadow-indigo-650/15"
            >
              <Mail size={14} />
              <span>Create Workspace Account</span>
            </button>

          </div>

          <div className="text-[10px] text-slate-500 text-center">
            Protecting system roles: <strong>Super Admin & General Users only</strong>
          </div>

        </div>
      )}

      {/* ================= 4. REGISTER FORM STAGE ================= */}
      {stage === 'register' && (
        <div id="register-stage" className="bg-slate-950 border border-slate-800 rounded-3xl max-w-lg w-full p-6 space-y-5 shadow-2xl animate-fadeIn">
          
          <div className="flex justify-between items-center border-b border-slate-900 pb-3">
            <div>
              <h2 className="text-lg font-bold text-white">Create VSP User Account</h2>
              <p className="text-xs text-slate-400">Complete standard KYC registration parameters.</p>
            </div>
            
            <button
              onClick={() => setStage('auth_choice')}
              className="p-1.5 bg-slate-900 hover:bg-slate-800 rounded-full text-slate-400"
            >
              <ArrowLeft size={14} />
            </button>
          </div>

          <form onSubmit={handleRegisterSubmit} className="space-y-4">
            
            {/* Row 1: Name */}
            <div className="grid grid-cols-2 gap-3">
              <div className="space-y-1">
                <label className="text-[10px] font-bold uppercase text-slate-400 block h-4">First Name</label>
                <input
                  type="text"
                  value={firstName}
                  onChange={(e) => setFirstName(e.target.value)}
                  className="w-full p-2.5 bg-slate-900 border border-slate-800 rounded-xl text-xs text-slate-100 focus:outline-none"
                  placeholder="Kunal"
                  required
                />
              </div>

              <div className="space-y-1">
                <label className="text-[10px] font-bold uppercase text-slate-400 block h-4">Last Name</label>
                <input
                  type="text"
                  value={lastName}
                  onChange={(e) => setLastName(e.target.value)}
                  className="w-full p-2.5 bg-slate-900 border border-slate-800 rounded-xl text-xs text-slate-100 focus:outline-none"
                  placeholder="Shah"
                  required
                />
              </div>
            </div>

            {/* Row 2: Contact Info */}
            <div className="grid grid-cols-1 sm:grid-cols-2 gap-3">
              <div className="space-y-1">
                <label className="text-[10px] font-bold uppercase text-slate-400 block h-4">Mobile Number (+OTP)</label>
                <input
                  type="tel"
                  value={mobileNumber}
                  onChange={(e) => setMobileNumber(e.target.value)}
                  className="w-full p-2.5 bg-slate-900 border border-slate-800 rounded-xl text-xs text-slate-100 focus:outline-none"
                  placeholder="+91 99887 76655"
                  required
                />
              </div>

              <div className="space-y-1">
                <label className="text-[10px] font-bold uppercase text-slate-400 block h-4">Email Address</label>
                <input
                  type="email"
                  value={email}
                  onChange={(e) => setEmail(e.target.value)}
                  className="w-full p-2.5 bg-slate-900 border border-slate-800 rounded-xl text-xs text-slate-100 focus:outline-none"
                  placeholder="ceo@credstory.com"
                  required
                />
              </div>
            </div>

            {/* Row 3: Passwords */}
            <div className="grid grid-cols-2 gap-3">
              <div className="space-y-1">
                <label className="text-[10px] font-bold uppercase text-slate-400 block h-4">Password</label>
                <input
                  type="password"
                  value={password}
                  onChange={(e) => setPassword(e.target.value)}
                  className="w-full p-2.5 bg-slate-900 border border-slate-800 rounded-xl text-xs text-slate-100 focus:outline-none"
                  required
                />
              </div>

              <div className="space-y-1">
                <label className="text-[10px] font-bold uppercase text-slate-400 block h-4">Confirm Password</label>
                <input
                  type="password"
                  value={confirmPassword}
                  onChange={(e) => setConfirmPassword(e.target.value)}
                  className="w-full p-2.5 bg-slate-900 border border-slate-800 rounded-xl text-xs text-slate-100 focus:outline-none"
                  required
                />
              </div>
            </div>

            {/* Row 4: Country, City */}
            <div className="grid grid-cols-2 gap-3">
              <div className="space-y-1">
                <label className="text-[10px] font-bold uppercase text-slate-400 block h-4">Country</label>
                <select
                  value={country}
                  onChange={(e) => setCountry(e.target.value)}
                  className="w-full p-2.5 bg-slate-900 border border-slate-800 rounded-xl text-xs text-slate-100 focus:outline-none"
                >
                  <option value="India">India 🇮🇳</option>
                  <option value="USA">USA 🇺🇸</option>
                </select>
              </div>

              <div className="space-y-1">
                <label className="text-[10px] font-bold uppercase text-slate-400 block h-4">City</label>
                <input
                  type="text"
                  value={city}
                  onChange={(e) => setCity(e.target.value)}
                  className="w-full p-2.5 bg-slate-900 border border-slate-800 rounded-xl text-xs text-slate-100 focus:outline-none"
                  placeholder="Hyderabad"
                  required
                />
              </div>
            </div>

            {/* Row 5: Optional Company Name */}
            <div className="space-y-1">
              <label className="text-[10px] font-bold uppercase text-slate-400 block h-4">Company Name (Optional)</label>
              <input
                type="text"
                value={companyName}
                onChange={(e) => setCompanyName(e.target.value)}
                className="w-full p-2.5 bg-slate-900 border border-slate-800 rounded-xl text-xs text-slate-100 focus:outline-none"
                placeholder="CRED Story Ltd"
              />
            </div>

            {/* Avatar simulation */}
            <div className="flex items-center gap-3 bg-slate-900 p-3 rounded-2xl border border-slate-800">
              <img src={profileImage} alt="Avatar profile" className="h-10 w-10 rounded-full bg-slate-800 border" referrerPolicy="no-referrer" />
              <div>
                <span className="text-[10px] text-slate-400 block font-bold uppercase">Mock Profile Image</span>
                <button
                  type="button"
                  onClick={() => setProfileImage('https://images.unsplash.com/photo-1544005313-94ddf0286df2?auto=format&fit=crop&w=150&h=150&q=80')}
                  className="inline-flex items-center gap-1 text-[9px] text-indigo-400 font-bold hover:underline"
                >
                  <ImageIcon size={11} />
                  <span>Cycle Avatar</span>
                </button>
              </div>
            </div>

            {/* Terms and provisions */}
            <div className="flex items-start gap-2 pt-1">
              <input
                type="checkbox"
                checked={acceptTerms}
                onChange={(e) => setAcceptTerms(e.target.checked)}
                className="accent-indigo-500 mt-0.5"
                required
              />
              <span className="text-[10px] text-slate-400 leading-normal">
                I accept and certify the terms & conditions of the VSP Coworking Hub and financial legal provisions.
              </span>
            </div>

            <button
              type="submit"
              className="w-full py-2.5 bg-indigo-600 hover:bg-indigo-700 text-white font-bold text-xs uppercase tracking-wider rounded-xl transition-all shadow-lg cursor-pointer"
            >
              Step 5: Generate Smart Mobile OTP
            </button>

          </form>

        </div>
      )}

      {/* ================= 5. OTP VERIFICATION STAGE ================= */}
      {stage === 'otp' && (
        <div id="otp-stage" className="bg-slate-950 border border-slate-800 rounded-3xl max-w-sm w-full p-6 space-y-5 shadow-2xl animate-scaleIn text-center">
          
          <div className="inline-flex h-12 w-12 rounded-full bg-indigo-950 text-indigo-400 items-center justify-center border border-indigo-805">
            <Smartphone size={22} className="animate-bounce" />
          </div>

          <div className="space-y-2">
            <h2 className="text-lg font-bold text-white">OTP Code Verification</h2>
            <p className="text-xs text-slate-400">
              We generated a secure verification token and sent it to <strong className="text-slate-200">{mobileNumber}</strong>.
            </p>
          </div>

          {/* OTP Box inputs */}
          <div className="flex justify-center gap-2 py-2">
            {otpCode.map((char, index) => (
              <input
                id={`otp-field-${index}`}
                key={index}
                type="text"
                maxLength={1}
                value={char}
                onChange={(e) => {
                  const val = e.target.value.replace(/\D/g, '');
                  const newOtp = [...otpCode];
                  newOtp[index] = val;
                  setOtpCode(newOtp);

                  // Shift focus next
                  if (val && index < 3) {
                    const nextField = document.getElementById(`otp-field-${index + 1}`);
                    nextField?.focus();
                  }
                }}
                className="h-12 w-12 text-center bg-slate-900 border border-slate-800 text-lg font-bold text-white rounded-xl focus:border-indigo-500 outline-none"
              />
            ))}
          </div>

          <div className="text-xs text-slate-450 font-mono">
            {otpTimer > 0 ? (
              <span>Resend OTP available in <strong className="text-slate-200">{otpTimer}s</strong></span>
            ) : (
              <button 
                type="button" 
                onClick={() => setOtpTimer(59)}
                className="text-indigo-400 font-bold hover:underline"
              >
                Resend SMS Code
              </button>
            )}
          </div>

          <div className="pt-2 flex gap-2">
            <button
              onClick={() => setStage('register')}
              className="flex-1 py-2 rounded-xl bg-slate-900 hover:bg-slate-850 text-slate-400 text-xs font-semibold cursor-pointer"
            >
              Back
            </button>
            <button
              id="confirm-otp-btn"
              onClick={handleOtpConfirm}
              className="flex-1 py-2 rounded-xl bg-indigo-600 hover:bg-indigo-700 text-white text-xs font-bold cursor-pointer"
            >
              Verify OTP
            </button>
          </div>

          <p className="text-[10px] text-slate-500 italic">
            Enter any digit parameters to proceed inside the mock sandbox environment.
          </p>

        </div>
      )}

      {/* ================= 6. PROFILE COMPLETE WELCOME SCREEN ================= */}
      {stage === 'profile_complete' && (
        <div id="welcome-stage" className="text-center space-y-4 max-w-sm animate-scaleIn">
          <div className="inline-flex h-14 w-14 rounded-full bg-emerald-500/25 text-emerald-400 items-center justify-center border border-emerald-550/20 text-2xl font-bold">
            ✓
          </div>
          
          <div className="space-y-1">
            <h2 className="text-xl font-bold text-white tracking-tight">Identity Fully Verified</h2>
            <p className="text-[11px] text-slate-400 font-sans">
              Configuring live dashboard workspace settings... Welcome to CoSpace.
            </p>
          </div>

          <div className="w-16 h-1 bg-indigo-505 mx-auto rounded animate-pulse" />
        </div>
      )}

    </div>
  );
}
