// Works out shift rosters. Every date is UTC, which is also Ghana's time zone.

const DAY_MS = 24 * 60 * 60 * 1000;

export const SHIFT_CODES = ['WD', 'MS', 'AS', 'NS', 'OF', 'HO', 'LV', 'NA'];
export const ON_DUTY_CODES = ['WD', 'MS', 'AS', 'NS'];

const twoDigits = (number) => String(number).padStart(2, '0');

/** The run date's month and the next two, as "yyyy-MM". */
export function rosterMonths(now) {
  return [0, 1, 2].map((offset) => {
    const month = new Date(Date.UTC(now.getUTCFullYear(), now.getUTCMonth() + offset, 1));
    return `${month.getUTCFullYear()}-${twoDigits(month.getUTCMonth() + 1)}`;
  });
}

/**
 * One clinician's codes for one month: {"01": "MS", "02": "WD", ...}.
 * `holidays` is a Set of "yyyy-MM-dd".
 *
 * The code depends only on the date, never on when the script runs, so running
 * it again next month does not change the days already shown to patients.
 */
export function monthCodes(clinician, monthKey, holidays) {
  const [year, month] = monthKey.split('-').map(Number);
  const daysInMonth = new Date(Date.UTC(year, month, 0)).getUTCDate();
  const codes = {};
  for (let day = 1; day <= daysInMonth; day++) {
    codes[twoDigits(day)] = codeFor(clinician, year, month, day, holidays);
  }
  return codes;
}

function codeFor(clinician, year, month, day, holidays) {
  // 1 January 1970 was a Thursday. Adding 3 makes each block of 7 start on Monday.
  const days = Date.UTC(year, month - 1, day) / DAY_MS + 3;
  const week = clinician.weeks[Math.floor(days / 7) % clinician.weeks.length];
  const usual = week.split(' ')[days % 7];

  if (!clinician.worksHolidays && holidays.has(`${year}-${twoDigits(month)}-${twoDigits(day)}`)) {
    return 'HO';
  }
  // Leave comes once every three months, so any roster we seed shows some.
  const { leave } = clinician;
  const onLeave =
    leave && month % 3 === leave.monthOfThree && day >= leave.from && day <= leave.to;
  return onLeave && ON_DUTY_CODES.includes(usual) ? 'LV' : usual;
}
