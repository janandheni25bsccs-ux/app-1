/**
 * Pure date and time utility helpers for CalendarCraft.
 * ISO day-of-week convention: 1 = Monday ... 7 = Sunday
 */

export function startOfDay(date) {
  const d = new Date(date);
  d.setHours(0, 0, 0, 0);
  return d;
}

export function addDays(date, days) {
  const d = new Date(date);
  d.setDate(d.getDate() + days);
  return d;
}

export function isSameDay(a, b) {
  const da = new Date(a);
  const db = new Date(b);
  return (
    da.getFullYear() === db.getFullYear() &&
    da.getMonth() === db.getMonth() &&
    da.getDate() === db.getDate()
  );
}

export function isToday(date) {
  return isSameDay(date, new Date());
}

/** 1 = Mon ... 7 = Sun */
export function getIsoWeekday(date) {
  const jsDay = new Date(date).getDay();
  return jsDay === 0 ? 7 : jsDay;
}

/** Returns Monday of the week containing `date`. */
export function startOfWeek(date) {
  const d = startOfDay(date);
  const iso = getIsoWeekday(d);
  return addDays(d, -(iso - 1));
}

export function getMinutesOfDay(date) {
  const d = new Date(date);
  return d.getHours() * 60 + d.getMinutes();
}

export function atMinutes(dayDate, minutesFromMidnight) {
  const d = startOfDay(dayDate);
  d.setMinutes(minutesFromMidnight);
  return d;
}

export function toDateInputValue(date) {
  const d = new Date(date);
  const y = d.getFullYear();
  const m = String(d.getMonth() + 1).padStart(2, '0');
  const day = String(d.getDate()).padStart(2, '0');
  return `${y}-${m}-${day}`;
}

export function toTimeInputValue(date) {
  const d = new Date(date);
  const h = String(d.getHours()).padStart(2, '0');
  const m = String(d.getMinutes()).padStart(2, '0');
  return `${h}:${m}`;
}

export function parseDateAndTime(dateStr, timeStr) {
  const [y, m, day] = dateStr.split('-').map(Number);
  const [h, min] = timeStr.split(':').map(Number);
  return new Date(y, m - 1, day, h, min, 0, 0);
}

export function minutesToTimeString(totalMinutes) {
  const clamped = Math.max(0, Math.min(24 * 60 - 1, Math.round(totalMinutes)));
  const h = Math.floor(clamped / 60);
  const m = clamped % 60;
  return `${String(h).padStart(2, '0')}:${String(m).padStart(2, '0')}`;
}

export function timeStringToMinutes(str) {
  if (!str || !str.includes(':')) return 0;
  const [h, m] = str.split(':').map(Number);
  return h * 60 + m;
}

export function formatTime(dateOrIso) {
  const d = new Date(dateOrIso);
  return d.toLocaleTimeString([], { hour: 'numeric', minute: '2-digit' });
}

export function formatMinuteLabel(minutes) {
  const d = atMinutes(new Date(), minutes);
  return formatTime(d);
}

export function formatShortDate(dateOrIso) {
  const d = new Date(dateOrIso);
  return d.toLocaleDateString([], { weekday: 'short', month: 'short', day: 'numeric' });
}

export function formatLongDate(dateOrIso) {
  const d = new Date(dateOrIso);
  return d.toLocaleDateString([], {
    weekday: 'long',
    month: 'long',
    day: 'numeric',
    year: 'numeric',
  });
}

export function formatMonthYear(date) {
  return new Date(date).toLocaleDateString([], { month: 'long', year: 'numeric' });
}

export function formatDayName(date) {
  return new Date(date).toLocaleDateString([], { weekday: 'short' });
}

export function formatDuration(minutes) {
  if (minutes < 60) return `${Math.round(minutes)}m`;
  const h = Math.floor(minutes / 60);
  const m = Math.round(minutes % 60);
  return m === 0 ? `${h}h` : `${h}h ${m}m`;
}

export function durationMinutesBetween(startIso, endIso) {
  return Math.max(0, Math.round((new Date(endIso).getTime() - new Date(startIso).getTime()) / 60000));
}

export function getMonthGridDates(anchorDate) {
  const first = new Date(anchorDate.getFullYear(), anchorDate.getMonth(), 1);
  const gridStart = startOfWeek(first);
  const days = [];
  for (let i = 0; i < 42; i++) {
    days.push(addDays(gridStart, i));
  }
  return days;
}

export function eventOccursOnDay(event, dayDate) {
  const dayStart = startOfDay(dayDate).getTime();
  const dayEnd = addDays(dayStart, 1).getTime();
  const evStart = new Date(event.startTime).getTime();
  const evEnd = new Date(event.endTime).getTime();
  return evStart < dayEnd && evEnd > dayStart;
}

export function slugify(text) {
  return String(text || '')
    .toLowerCase()
    .trim()
    .replace(/[^a-z0-9]+/g, '-')
    .replace(/^-+|-+$/g, '') || 'my-calendar';
}
