import { useTripTopParticipant } from "../../services/dashboard/use-triptopparticipant";

export default function TopTripParticipantList() {
  const { data, isLoading } = useTripTopParticipant();

  return (
    <div className="bg-white p-4 rounded-2xl shadow space-y-3 h-full">
      <h1 className="text-xl font-semibold">Destinasi dengan peserta terbanyak</h1>

      <ul className="list-decimal flex flex-col gap-y-8 px-3">
        {isLoading ? (
          <li className="flex">Memuat data ....</li>
        ) : (
          data.map((item: any, index: number) => (
            <>
              <li key={index} className="flex items-center justify-between text-xl">
                <div className="space-x-2">
                  <span>{index + 1}.</span>
                  <span>{item.title}</span>
                </div>
                <span>{item.total}</span>
              </li>
              <hr />
            </>
          ))
        )}
      </ul>
    </div>
  );
}
