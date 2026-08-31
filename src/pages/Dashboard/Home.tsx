import { LayoutDashboard } from "lucide-react";
import PageMeta from "../../components/common/PageMeta";

export default function Home() {
  return (
    <>
      <PageMeta
        title="Agent Panel Dashboard"
        description="Dashboard untuk Agent Panel Travel Buddies."
      />
      
      <div className="">
        {/* Header */}
        <div className="mb-6">
          <h1 className="text-xl font-bold text-gray-900">Dashboard</h1>
          <p className="text-sm text-gray-500 mt-0.5">Overview & analytics (coming soon)</p>
        </div>

        {/* Coming Soon Card */}
        <div className="bg-white rounded-xl border border-gray-100 shadow-sm p-12 min-h-[400px] flex flex-col items-center justify-center">
          <div className="w-16 h-16 bg-gray-50 rounded-full flex items-center justify-center mb-6">
            <LayoutDashboard className="w-8 h-8 text-gray-500" strokeWidth={1.5} />
          </div>
          <h2 className="text-lg font-bold text-gray-900 mb-2">
            Dashboard Coming Soon
          </h2>
          <p className="text-sm text-gray-500 text-center max-w-md">
            Dashboard content will be available soon. You'll be able to see booking analytics, revenue overview, and more.
          </p>
        </div>
      </div>
    </>
  );
}