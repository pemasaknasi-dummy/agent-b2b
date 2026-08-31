export function formatTimeAgo(isoDate: string) {
  const now = Date.now();
  const past = new Date(isoDate).getTime();
  const diffSec = Math.floor((now - past) / 1000);

  if (diffSec < 60) {
    return `${diffSec} detik yang lalu`;
  }

  const diffMin = Math.floor(diffSec / 60);
  if (diffMin < 60) {
    return `${diffMin} menit yang lalu`;
  }

  const diffHr = Math.floor(diffMin / 60);
  if (diffHr < 24) {
    return `${diffHr} jam yang lalu`;
  }

  const diffDay = Math.floor(diffHr / 24);
  if (diffDay < 7) {
    return `${diffDay} hari yang lalu`;
  }

  const diffWeek = Math.floor(diffDay / 7);
  if (diffWeek < 4) {
    return `${diffWeek} minggu yang lalu`;
  }

  // ≥ 1 month → absolute date
  return new Date(isoDate).toLocaleDateString();
}
