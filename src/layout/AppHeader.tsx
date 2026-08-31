import { useState, useRef, useEffect } from "react";
import { Link, useLocation } from "react-router";
import { Menu, Plus, X, User, Plane, Train, Building2, Briefcase, ChevronDown, Hotel } from "lucide-react";
import { useAuth } from "../context/AuthContext";

const navLinks = [
  { label: "Beranda", path: "/" },
  { label: "Dashboard", path: "/dashboard" },
  { label: "Daftar Booking", path: "/booking" },
];

const AppHeader: React.FC = () => {
  const location = useLocation();
  const { logout, user } = useAuth();
  const [mobileMenuOpen, setMobileMenuOpen] = useState(false);
  const [userMenuOpen, setUserMenuOpen] = useState(false);
  const [bookingMenuOpen, setBookingMenuOpen] = useState(false);
  const desktopUserMenuRef = useRef<HTMLDivElement>(null);
  const mobileUserMenuRef = useRef<HTMLDivElement>(null);
  const desktopBookingMenuRef = useRef<HTMLDivElement>(null);
  const mobileBookingMenuRef = useRef<HTMLDivElement>(null);

  const isActive = (path: string) => {
    if (path === "/" && (location.pathname === "/" || location.pathname === "/beranda")) return true;
    if (path === "/dashboard" && location.pathname === "/dashboard") return true;
    if (path === "/booking" && location.pathname === "/booking") return true;
    return false;
  };

  // Close mobile menu on route change
  useEffect(() => {
    setMobileMenuOpen(false);
    setUserMenuOpen(false);
    setBookingMenuOpen(false);
  }, [location.pathname]);

  // Close menus on click outside
  useEffect(() => {
    const handler = (e: MouseEvent) => {
      const target = e.target as Node;
      const isOutsideUserDesktop = desktopUserMenuRef.current ? !desktopUserMenuRef.current.contains(target) : true;
      const isOutsideUserMobile = mobileUserMenuRef.current ? !mobileUserMenuRef.current.contains(target) : true;
      
      if (isOutsideUserDesktop && isOutsideUserMobile) {
        setUserMenuOpen(false);
      }

      const isOutsideBookingDesktop = desktopBookingMenuRef.current ? !desktopBookingMenuRef.current.contains(target) : true;
      const isOutsideBookingMobile = mobileBookingMenuRef.current ? !mobileBookingMenuRef.current.contains(target) : true;
      
      if (isOutsideBookingDesktop && isOutsideBookingMobile) {
        setBookingMenuOpen(false);
      }
    };
    document.addEventListener("mousedown", handler);
    return () => document.removeEventListener("mousedown", handler);
  }, []);

  return (
    <header className="sticky top-0 z-50 bg-white border-b border-gray-200 shadow-sm">
      <div className="max-w-7xl mx-auto px-4 sm:px-6">
        <div className="flex items-center justify-between h-16">
          {/* Left: Logo */}
          <Link to="/" className="flex items-center gap-2.5 shrink-0">
            <img
              src="/images/logo/logo-tb.png"
              alt="Logo"
              className="w-auto h-10"
            />
          </Link>

          {/* Center: Nav Links (Desktop) */}
          <nav className="hidden md:flex items-center gap-1">
            {navLinks.map((link) => (
              <Link
                key={link.path}
                to={link.path}
                className={`px-4 py-2 text-sm font-medium rounded-lg transition-colors duration-200 ${
                  isActive(link.path)
                    ? "text-blue-600 bg-blue-50"
                    : "text-gray-500 hover:text-gray-900 hover:bg-gray-50"
                }`}
              >
                {link.label}
              </Link>
            ))}
          </nav>

          {/* Right: Actions (Desktop) */}
          <div className="hidden md:flex items-center gap-3">
            {/* Desktop Booking Dropdown */}
            <div className="relative" ref={desktopBookingMenuRef}>
              <button
                onClick={() => setBookingMenuOpen(!bookingMenuOpen)}
                className="inline-flex items-center gap-1.5 px-4 py-2 bg-primary-500 hover:bg-primary-600 text-white text-sm font-medium rounded-lg transition-colors duration-200 shadow-sm"
              >
                <Plus className="w-4 h-4" />
                <span>Booking</span>
                <ChevronDown className={`w-3.5 h-3.5 transition-transform ${bookingMenuOpen ? "rotate-180" : ""}`} />
              </button>

              {bookingMenuOpen && (
                <div className="absolute right-0 top-full mt-2 w-56 bg-white border border-gray-200 rounded-xl shadow-lg py-1.5 z-50">
                  <Link
                    to="/booking/flight"
                    onClick={() => setBookingMenuOpen(false)}
                    className="flex items-center justify-between px-4 py-2.5 text-sm text-gray-700 hover:bg-slate-50 hover:text-blue-600 transition-colors group"
                  >
                    <div className="flex items-center gap-3">
                      <div className="w-8 h-8 rounded-full bg-slate-100 flex items-center justify-center group-hover:bg-blue-50 text-slate-500 group-hover:text-blue-600 transition-colors">
                        <Plane className="w-4 h-4" />
                      </div>
                      <span className="font-medium">Tiket Pesawat</span>
                    </div>
                    <span className="text-[10px] font-extrabold px-1.5 py-0.5 bg-amber-100 text-amber-800 rounded border border-amber-200">
                      Soon
                    </span>
                  </Link>
                  <Link
                    to="/booking/train"
                    onClick={() => setBookingMenuOpen(false)}
                    className="flex items-center justify-between px-4 py-2.5 text-sm text-gray-700 hover:bg-slate-50 hover:text-blue-600 transition-colors group"
                  >
                    <div className="flex items-center gap-3">
                      <div className="w-8 h-8 rounded-full bg-slate-100 flex items-center justify-center group-hover:bg-orange-50 text-slate-500 group-hover:text-orange-500 transition-colors">
                        <Train className="w-4 h-4" />
                      </div>
                      <span className="font-medium">Tiket Kereta Api</span>
                    </div>
                    <span className="text-[10px] font-extrabold px-1.5 py-0.5 bg-amber-100 text-amber-800 rounded border border-amber-200">
                      Soon
                    </span>
                  </Link>
                  <Link
                    to="/booking/hotel"
                    onClick={() => setBookingMenuOpen(false)}
                    className="flex items-center justify-between px-4 py-2.5 text-sm text-gray-700 hover:bg-slate-50 hover:text-blue-600 transition-colors group"
                  >
                    <div className="flex items-center gap-3">
                      <div className="w-8 h-8 rounded-full bg-slate-100 flex items-center justify-center group-hover:bg-indigo-50 text-slate-500 group-hover:text-indigo-600 transition-colors">
                        <Building2 className="w-4 h-4" />
                      </div>
                      <span className="font-medium">Hotel</span>
                    </div>
                    <span className="text-[10px] font-extrabold px-1.5 py-0.5 bg-amber-100 text-amber-800 rounded border border-amber-200">
                      Soon
                    </span>
                  </Link>
                  <div className="h-px bg-gray-100 my-1 mx-4" />
                  <Link
                    to="/booking/open-trip/create"
                    onClick={() => setBookingMenuOpen(false)}
                    className="flex items-center gap-3 px-4 py-2.5 text-sm text-gray-700 hover:bg-slate-50 hover:text-primary-600 transition-colors group"
                  >
                    <div className="w-8 h-8 rounded-full bg-slate-100 flex items-center justify-center group-hover:bg-primary-50 text-slate-500 group-hover:text-primary-600 transition-colors">
                      <Briefcase className="w-4 h-4" />
                    </div>
                    <span className="font-medium">Open Trip</span>
                  </Link>
                    <Link
                    to="/booking/private-trip/create"
                    onClick={() => setBookingMenuOpen(false)}
                    className="flex items-center gap-3 px-4 py-2.5 text-sm text-gray-700 hover:bg-slate-50 hover:text-[#FE5E00] transition-colors group"
                  >
                    <div className="w-8 h-8 rounded-full bg-slate-100 flex items-center justify-center group-hover:bg-[#f7d1bb] text-slate-500 group-hover:text-[#FE5E00] transition-colors">
                      <Hotel className="w-4 h-4" />
                    </div>
                    <span className="font-medium">Private Trip</span>
                  </Link>
                </div>
              )}
            </div>

            {/* Desktop User Dropdown */}
            <div className="relative" ref={desktopUserMenuRef}>
              <button
                onClick={() => setUserMenuOpen(!userMenuOpen)}
                className="flex items-center gap-2 text-gray-700 hover:text-gray-900 transition-colors"
              >
                <div className="w-9 h-9 rounded-full bg-gray-200 flex items-center justify-center">
                  <User className="w-5 h-5 text-gray-500" />
                </div>
                <span className="text-sm font-medium">{user?.name}</span>
                <svg
                  className={`w-4 h-4 text-gray-400 transition-transform ${userMenuOpen ? "rotate-180" : ""}`}
                  fill="none" viewBox="0 0 24 24" stroke="currentColor"
                >
                  <path strokeLinecap="round" strokeLinejoin="round" strokeWidth={2} d="M19 9l-7 7-7-7" />
                </svg>
              </button>
              {userMenuOpen && (
                <div className="absolute right-0 top-full mt-2 w-48 bg-white border border-gray-200 rounded-xl shadow-lg py-1.5 z-50">
                  <Link
                    to="/agent/profile"
                    onClick={() => { setUserMenuOpen(false); }}
                    className="block w-full text-left px-4 py-2.5 text-sm text-gray-700 hover:bg-gray-50 font-medium"
                  >
                    Profil Agent
                  </Link>
                  <Link
                    to="/account/change-password"
                    onClick={() => { setUserMenuOpen(false); }}
                    className="block w-full text-left px-4 py-2.5 text-sm text-gray-700 hover:bg-gray-50 font-medium"
                  >
                    Ganti Password
                  </Link>
                  <div className="border-t border-gray-100 my-1" />
                  <button
                    onClick={() => { setUserMenuOpen(false); logout(); }}
                    className="w-full text-left px-4 py-2.5 text-sm text-red-600 hover:bg-red-50 font-medium"
                  >
                    Logout
                  </button>
                </div>
              )}
            </div>
          </div>

          {/* Mobile: Actions */}
          <div className="flex md:hidden items-center gap-1">
            {/* Mobile + Button with Dropdown */}
            <div className="relative" ref={mobileBookingMenuRef}>
              <button
                onClick={() => setBookingMenuOpen(!bookingMenuOpen)}
                className="w-9 h-9 flex items-center justify-center bg-blue-600 hover:bg-blue-700 text-white rounded-lg transition-colors"
              >
                <Plus className="w-5 h-5" />
              </button>
              {bookingMenuOpen && (
                <div className="absolute right-0 top-full mt-2 w-56 bg-white border border-gray-200 rounded-xl shadow-lg py-1.5 z-50">
                  <Link
                    to="/booking/flight"
                    onClick={() => setBookingMenuOpen(false)}
                    className="flex items-center justify-between px-4 py-2.5 text-sm text-gray-700 hover:bg-slate-50 transition-colors"
                  >
                    <div className="flex items-center gap-3">
                      <Plane className="w-4 h-4 text-blue-600" />
                      <span className="font-medium">Tiket Pesawat</span>
                    </div>
                    <span className="text-[10px] font-extrabold px-1.5 py-0.5 bg-amber-100 text-amber-800 rounded border border-amber-200">
                      Soon
                    </span>
                  </Link>
                  <Link
                    to="/booking/train"
                    onClick={() => setBookingMenuOpen(false)}
                    className="flex items-center justify-between px-4 py-2.5 text-sm text-gray-700 hover:bg-slate-50 transition-colors"
                  >
                    <div className="flex items-center gap-3">
                      <Train className="w-4 h-4 text-orange-500" />
                      <span className="font-medium">Tiket Kereta Api</span>
                    </div>
                    <span className="text-[10px] font-extrabold px-1.5 py-0.5 bg-amber-100 text-amber-800 rounded border border-amber-200">
                      Soon
                    </span>
                  </Link>
                  <Link
                    to="/booking/hotel"
                    onClick={() => setBookingMenuOpen(false)}
                    className="flex items-center justify-between px-4 py-2.5 text-sm text-gray-700 hover:bg-slate-50 transition-colors"
                  >
                    <div className="flex items-center gap-3">
                      <Building2 className="w-4 h-4 text-indigo-600" />
                      <span className="font-medium">Hotel</span>
                    </div>
                    <span className="text-[10px] font-extrabold px-1.5 py-0.5 bg-amber-100 text-amber-800 rounded border border-amber-200">
                      Soon
                    </span>
                  </Link>
                  <div className="h-px bg-gray-100 my-1 mx-4" />
                  <Link
                    to="/booking/create"
                    onClick={() => setBookingMenuOpen(false)}
                    className="flex items-center gap-3 px-4 py-2.5 text-sm text-gray-700 hover:bg-slate-50 transition-colors"
                  >
                    <Briefcase className="w-4 h-4 text-blue-600" />
                    <span className="font-medium">Paket Trip</span>
                  </Link>
                </div>
              )}
            </div>

            {/* Mobile User Icon with Dropdown */}
            <div className="relative" ref={mobileUserMenuRef}>
              <button
                onClick={() => setUserMenuOpen(!userMenuOpen)}
                className="w-9 h-9 flex items-center justify-center text-gray-500 hover:text-gray-700 transition-colors"
              >
                <User className="w-5 h-5" />
              </button>
              {userMenuOpen && (
                <div className="absolute right-0 top-full mt-2 w-48 bg-white border border-gray-200 rounded-xl shadow-lg py-1.5 z-50">
                  <Link
                    to="/agent/profile"
                    onClick={() => { setUserMenuOpen(false); }}
                    className="block w-full text-left px-4 py-2.5 text-sm text-gray-700 hover:bg-gray-50 font-medium"
                  >
                    Profil Agent
                  </Link>
                  <Link
                    to="/account/change-password"
                    onClick={() => { setUserMenuOpen(false); }}
                    className="block w-full text-left px-4 py-2.5 text-sm text-gray-700 hover:bg-gray-50 font-medium"
                  >
                    Ganti Password
                  </Link>
                  <div className="border-t border-gray-100 my-1" />
                  <button
                    onClick={() => { setUserMenuOpen(false); logout(); }}
                    className="w-full text-left px-4 py-2.5 text-sm text-red-600 hover:bg-red-50 font-medium"
                  >
                    Logout
                  </button>
                </div>
              )}
            </div>

            {/* Hamburger */}
            <button
              onClick={() => setMobileMenuOpen(!mobileMenuOpen)}
              className="w-9 h-9 flex items-center justify-center text-gray-500 hover:text-gray-900 transition-colors"
            >
              {mobileMenuOpen ? (
                <X className="w-5 h-5" />
              ) : (
                <Menu className="w-5 h-5" />
              )}
            </button>
          </div>
        </div>
      </div>

      {/* Mobile Nav Menu */}
      {mobileMenuOpen && (
        <div className="md:hidden border-t border-gray-200 bg-white">
          <div className="px-4 py-2">
            {navLinks.map((link) => (
              <Link
                key={link.path}
                to={link.path}
                className={`block px-4 py-3 rounded-lg text-sm font-medium transition-colors ${
                  isActive(link.path)
                    ? "text-blue-600 bg-blue-50"
                    : "text-gray-700 hover:bg-gray-50"
                }`}
              >
                {link.label}
              </Link>
            ))}
          </div>
        </div>
      )}
    </header>
  );
};

export default AppHeader;
