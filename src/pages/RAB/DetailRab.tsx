import { ArrowLeft, MapPin, Megaphone, Shield, User, Wallet } from "lucide-react";
import { TripDetailSection } from "../../components/RAB/TripDetailSection";
import { TransportasiSection } from "../../components/RAB/TransportasiSection";
import { OprationalCost } from "../../components/RAB/OprationalCost";
import { SummaryPanelRab } from "../../components/RAB/SummaryPanelRab";
import ViewSelector from "../../components/RAB/ViewerSelect";

export default function DetailRab() {
  return (
    <div className="space-y-6 sm:space-y-10">
      <button className="flex items-center mb-4 gap-x-3 hover:underline hover:text-blue-500 transition-all duration-200">
        <ArrowLeft /> Kembali ke list RAB
      </button>
      {/* Header */}
      <header className="bg-white p-3 sm:p-4 lg:p-5 rounded-md">
        <div className="flex flex-col lg:flex-row items-start lg:items-center justify-between gap-4 lg:gap-0">
          {/* Left Section - Title & Breadcrumb */}
          <div className="w-full lg:w-auto">
            <div className="flex items-center gap-x-2 sm:gap-x-3">
              <div className="bg-blue-500 p-2 rounded-lg flex-shrink-0">
                <MapPin color="white" className="w-6 h-6 sm:w-7 sm:h-7 lg:w-[34px] lg:h-[34px]" />
              </div>
              <div className="min-w-0 flex-1">
                <h1 className="font-bold text-lg sm:text-xl lg:text-2xl">RAB Trip</h1>
                <p className="text-xs sm:text-sm text-gray-500 truncate">
                  Trip {">"} RAB Management {">"} Snorkeling Di Peucang
                </p>
              </div>
            </div>
          </div>

          {/* Right Section - View Selector */}
          <div className="w-full lg:w-auto">
            <ViewSelector />
          </div>
        </div>
      </header>

      {/* Main Content */}
      <section className="grid grid-cols-1 lg:grid-cols-3 gap-5 lg:gap-6">
        {/* Left Column - Forms */}
        <div className="lg:col-span-2 space-y-6 lg:space-y-0">
          <TripDetailSection />
          <TransportasiSection />
          <OprationalCost />
        </div>

        {/* Right Column - Summary Panel */}
        <div className="lg:col-span-1 order-first lg:order-last">
          <div className="lg:sticky lg:top-24 lg:h-fit">
            <SummaryPanelRab />
          </div>
        </div>
      </section>
    </div>
  );
}
