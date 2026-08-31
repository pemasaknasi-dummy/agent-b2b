

import { Plane } from 'lucide-react';

export default function ComingSoon() {
  return (
    <div className="relative min-h-screen flex items-center justify-center overflow-hidden bg-slate-900 font-outfit">
      

      <div className="relative z-10 p-8 w-full max-w-lg">
        
        {/* Glassmorphism Card */}
        <div className="backdrop-blur-xl bg-white/10 border border-white/20 p-10 rounded-3xl shadow-[0_8px_32px_0_rgba(0,0,0,0.36)] text-center">
          
          <div className="mb-8 flex justify-center">
            {/* Animated Logo Container */}
            <div className="relative flex items-center justify-center p-2">
              <img 
                src="/images/logo/logo-tb-putih.svg" 
                alt="Travel Buddies Logo" 
                className="w-48 sm:w-56 h-auto drop-shadow-md"
              />
            </div>
          </div>

          <h1 className="text-4xl sm:text-5xl font-extrabold text-transparent bg-clip-text bg-gradient-to-r from-white to-blue-200 mb-4 tracking-tight drop-shadow-sm">
            Coming Soon
          </h1>
          
          <p className="text-lg text-blue-100/80 leading-relaxed mb-8">
            Portal Agen Travel Buddies sedang dalam pengembangan untuk memberikan pengalaman yang luar biasa. Kami akan segera hadir.
          </p>

          <div className="flex flex-col sm:flex-row items-center justify-center gap-4">
             <a 
               href="https://travelbuddies.co.id"
               className="w-full sm:w-auto px-8 py-3.5 rounded-xl bg-white/10 hover:bg-white/20 border border-white/10 text-white font-medium transition-all duration-300 ease-out hover:scale-[1.02] hover:shadow-lg focus:outline-none focus:ring-2 focus:ring-white/50 text-sm tracking-wide flex items-center justify-center gap-2 group"
             >
               Visit Main Site
               <Plane className="w-4 h-4 group-hover:translate-x-1 group-hover:-translate-y-1 transition-transform" />
             </a>
          </div>

        </div>
      </div>
      
      {/* Footer Branding */}
      <div className="absolute bottom-8 left-0 right-0 text-center text-slate-500/60 text-sm font-medium tracking-wider z-10 pointer-events-none">
         © {new Date().getFullYear()} Travel Buddies
      </div>

    </div>
  );
}
