import React from "react";

export default function AuthLayout({
  children,
}: {
  children: React.ReactNode;
}) {
  return (
    <div className="min-h-screen flex bg-gray-50">
      {/* Left side: Image/Banner (hidden on small screens) */}
      <div className="hidden lg:flex lg:w-1/2 relative bg-blue-900 overflow-hidden group">
        {/* Background Image with slight scale animation on hover for a premium feel */}
        <img
          src="https://images.unsplash.com/photo-1469854523086-cc02fe5d8800?q=80&w=2021&auto=format&fit=crop"
          alt="Travel Background"
          className="absolute inset-0 h-full w-full object-cover opacity-70 mix-blend-overlay group-hover:scale-105 transition-transform duration-1000 ease-in-out"
        />
        {/* Gradient Overlay */}
        <div className="absolute inset-0 bg-gradient-to-t from-black/80 via-blue-900/60 to-transparent" />
        
        {/* Content over image */}
        <div className="relative z-10 flex flex-col justify-end p-12 lg:p-20 h-full text-white w-full">
          <div className="mb-10">
            <span className="inline-block px-3 py-1 bg-white/20 backdrop-blur-md rounded-full text-xs font-semibold tracking-wider uppercase mb-6 border border-white/20">
              Agent Portal
            </span>
            <h1 className="text-4xl lg:text-5xl font-bold tracking-tight mb-6 leading-tight">
              Manage your <br />
              <span className="text-blue-300">travel business</span>
            </h1>
            <p className="text-lg text-gray-200 max-w-md leading-relaxed">
              Welcome back to the Travel Buddies Agent Panel. Connect with clients, manage bookings, and grow your agency seamlessly.
            </p>
          </div>
          
          <div className="flex gap-6 items-center">
            <div className="bg-white/10 backdrop-blur-md rounded-2xl p-5 border border-white/10 shadow-xl">
              <p className="text-3xl font-bold text-white mb-1">10k+</p>
              <p className="text-sm text-blue-200 font-medium">Happy Travelers</p>
            </div>
            <div className="bg-white/10 backdrop-blur-md rounded-2xl p-5 border border-white/10 shadow-xl">
              <p className="text-3xl font-bold text-white mb-1">500+</p>
              <p className="text-sm text-blue-200 font-medium">Active Agents</p>
            </div>
          </div>
        </div>
      </div>

      {/* Right side: Login Form */}
      <div className="flex-1 flex flex-col items-center justify-center p-6 sm:p-12 lg:p-16 relative bg-white">
        {/* Decorative background for mobile/tablet */}
        <div className="lg:hidden absolute inset-0 overflow-hidden pointer-events-none">
          <div className="absolute -top-40 -right-40 w-80 h-80 bg-blue-50 rounded-full opacity-60 blur-3xl" />
          <div className="absolute -bottom-40 -left-40 w-96 h-96 bg-gray-50 rounded-full opacity-60 blur-3xl" />
        </div>

        <div className="w-full max-w-md relative z-10">
          {/* Logo container */}
          <div className="text-center">
            <div className="inline-block p-4">
              <img
                width={180}
                className="mx-auto"
                src="/images/logo/logo-tb.png"
                alt="Travel Buddies Logo"
              />
            </div>
          </div>

          {/* Form Container */}
          <div className="bg-white md:bg-white/60 md:backdrop-blur-xl md:shadow-2xl md:shadow-gray-200/40 rounded-3xl md:border md:border-gray-100 p-6 md:p-10">
            {children}
          </div>

          {/* Footer */}
          {/* <p className="text-center text-sm text-gray-400 mt-10">
            © {new Date().getFullYear()} Travel Buddies. All rights reserved.
          </p> */}
        </div>
      </div>
    </div>
  );
}
