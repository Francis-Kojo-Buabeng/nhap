// Ghana's public holidays. The dates that cannot be worked out are in
// data/holidays.json: see README.md.

const DAY_MS = 24 * 60 * 60 * 1000;
const isoDate = (time) => new Date(time).toISOString().slice(0, 10);

/** One year's holidays, as a Set of "yyyy-MM-dd". */
export function holidaysIn(year, { fixed, moon, moved }) {
  const easter = easterSunday(year);
  const dates = [
    ...fixed.map((monthDay) => `${year}-${monthDay}`),
    isoDate(easter - 2 * DAY_MS), // Good Friday.
    isoDate(easter + DAY_MS), // Easter Monday.
    farmersDay(year),
    ...moon.filter((date) => date.startsWith(`${year}-`)),
  ];
  return new Set(dates.map((date) => moved[date] ?? date));
}

// The first Friday in December.
function farmersDay(year) {
  const weekday = new Date(Date.UTC(year, 11, 1)).getUTCDay(); // 5 = Friday.
  return isoDate(Date.UTC(year, 11, 1 + ((5 - weekday + 7) % 7)));
}

// The standard "anonymous Gregorian" method, which is only arithmetic: there is
// no simpler meaning to each step. The tests check it against known dates.
function easterSunday(year) {
  const a = year % 19;
  const b = Math.floor(year / 100);
  const c = year % 100;
  const d = (19 * a + b - Math.floor(b / 4) - Math.floor((b - Math.floor((b + 8) / 25) + 1) / 3) + 15) % 30;
  const e = (32 + 2 * (b % 4) + 2 * Math.floor(c / 4) - d - (c % 4)) % 7;
  const f = d + e - 7 * Math.floor((a + 11 * d + 22 * e) / 451) + 114;
  return Date.UTC(year, Math.floor(f / 31) - 1, (f % 31) + 1);
}
