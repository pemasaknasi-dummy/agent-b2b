import React from "react";
import { Rocket } from "lucide-react";
import PageMeta from "../../components/common/PageMeta";
import { useAuth } from "../../context/AuthContext";
import { useAgentById } from "../../services/agent/use-agent-profile";

interface ComingSoonProps {
  title?: string;
}

export default function ComingSoon({ title = "Segera Hadir" }: ComingSoonProps) {
  const { user } = useAuth();
  const agentId = user?.agent?.id;
  const { data: agentData } = useAgentById(agentId);

  const agent = agentData || user?.agent;
  const picName = agent?.picName || user?.name || "[Nama]";
  const agentName = agent?.name || "[Nama Perusahaan]";

  const rawMessage = `Halo Kak, saya ${picName} dari ${agentName}. 👋\n\nSaya melihat layanan *B2B Partnership/Agent* untuk tiket pesawat, hotel & kereta masih coming soon. Kira-kira *kapan program ini akan tersedia untuk agent* ya, Kak?\n\nTerima kasih 🙏`;
  const waUrl = `https://wa.me/6281252855032?text=${encodeURIComponent(rawMessage)}`;

  return (
    <div className="bg-slate-50 min-h-[calc(100vh-80px)] flex flex-col justify-center items-center py-12 px-6 font-outfit text-slate-800 antialiased">
      <PageMeta
        title={`${title} - Travel Buddies`}
        description="Platform travel masa depan yang lebih cerdas, cepat, dan tanpa ribet akan segera hadir untuk Anda."
      />

      <main className="w-full max-w-3xl mx-auto px-6 flex flex-col justify-center items-center relative z-10 text-center">
        {/* Badge */}
        <div className="inline-flex items-center gap-2 px-4 py-2 rounded-full bg-[#e0f3fa] text-[#25A6DD] text-sm font-semibold mb-8 border border-[#bce4f5] shadow-sm">
          <Rocket className="w-4 h-4 text-[#25A6DD]" />
          <span>Segera Hadir</span>
        </div>

        {/* Heading & Subtitle */}
        <div className="text-center">
          <h1 className="text-4xl md:text-5xl lg:text-6xl font-bold mb-6 text-slate-900 leading-tight tracking-tight">
            Bersiaplah Untuk <br className="hidden md:block" />
            <span className="text-[#25A6DD]">Petualangan Baru</span>
          </h1>
          <p className="text-lg md:text-xl text-slate-500 max-w-xl mx-auto leading-relaxed">
            Kami sedang merancang ulang pengalaman memesan tiket dan akomodasi. Platform travel masa depan yang lebih cerdas, cepat, dan tanpa ribet akan segera hadir untuk Anda.
          </p>
        </div>

        {/* WhatsApp Button */}
        <div className="mt-10 text-center">
          <a
            href={waUrl}
            target="_blank"
            rel="noopener noreferrer"
            className="inline-flex items-center gap-2.5 px-8 py-4 rounded-full bg-[#25D366] text-white font-medium text-lg hover:bg-[#128C7E] transition-all duration-300 shadow-[0_8px_20px_rgba(37,211,102,0.3)] hover:shadow-[0_12px_25px_rgba(18,140,126,0.4)] hover:-translate-y-1 cursor-pointer"
          >
            <span>Hubungi Admin</span>
          </a>
        </div>
      </main>
    </div>
  );
}
