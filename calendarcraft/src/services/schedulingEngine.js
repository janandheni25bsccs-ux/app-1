import { addDays, atMinutes, getIsoWeekday, startOfDay } from './dateUtils.js';

const MINUTE_MS = 60000;

/**
 * Returns non-all-day events sorted chronologically.
 */
function sortByStart(events) {
  return [...events]
    .filter((e) => !e.isAllDay)
    .sort((a, b) => new Date(a.startTime).getTime() - new Date(b.startTime).getTime());
}

/**
 * Sweep-line double-booking detector across the supplied events.
 * Returns array of ConflictPair objects: { id, first, second, overlapStart, overlapEnd, overlapMinutes }.
 */
export function detectConflicts(events) {
  const sorted = sortByStart(events);
  const conflicts = [];

  for (let i = 0; i < sorted.length; i++) {
    const a = sorted[i];
    const aStart = new Date(a.startTime).getTime();
    const aEnd = new Date(a.endTime).getTime();

    for (let j = i + 1; j < sorted.length; j++) {
      const b = sorted[j];
      const bStart = new Date(b.startTime).getTime();
      if (bStart >= aEnd) break; // sweep-line early exit

      const bEnd = new Date(b.endTime).getTime();
      const overlapStart = Math.max(aStart, bStart);
      const overlapEnd = Math.min(aEnd, bEnd);
      const overlapMinutes = Math.round((overlapEnd - overlapStart) / MINUTE_MS);

      if (overlapMinutes > 0) {
        conflicts.push({
          id: `${a.id}__${b.id}`,
          first: a,
          second: b,
          overlapStart: new Date(overlapStart).toISOString(),
          overlapEnd: new Date(overlapEnd).toISOString(),
          overlapMinutes,
        });
      }
    }
  }

  return conflicts;
}

/**
 * Returns a Set of event IDs that participate in at least one conflict.
 */
export function getConflictingEventIds(conflicts) {
  const ids = new Set();
  for (const c of conflicts) {
    ids.add(c.first.id);
    ids.add(c.second.id);
  }
  return ids;
}

/**
 * Checks whether a candidate event window overlaps existing events.
 */
export function findCandidateConflicts(events, candidateStart, candidateEnd, excludeEventId = null) {
  const startMs = new Date(candidateStart).getTime();
  const endMs = new Date(candidateEnd).getTime();
  if (!Number.isFinite(startMs) || !Number.isFinite(endMs) || endMs <= startMs) return [];

  return events.filter((e) => {
    if (e.id === excludeEventId || e.isAllDay) return false;
    const eStart = new Date(e.startTime).getTime();
    const eEnd = new Date(e.endTime).getTime();
    return eStart < endMs && eEnd > startMs;
  });
}

/**
 * Merges overlapping [startMs, endMs] intervals into disjoint sorted ranges.
 */
function mergeIntervals(intervals) {
  if (!intervals.length) return [];
  const sorted = [...intervals].sort((a, b) => a[0] - b[0]);
  const merged = [sorted[0]];
  for (let i = 1; i < sorted.length; i++) {
    const [s, e] = sorted[i];
    const last = merged[merged.length - 1];
    if (s <= last[1]) {
      last[1] = Math.max(last[1], e);
    } else {
      merged.push([s, e]);
    }
  }
  return merged;
}

/**
 * Builds busy intervals for a single day, padded by bufferMinutes.
 */
function getBusyIntervalsForDay(events, dayDate, windowStartMs, windowEndMs, bufferMs, excludeEventId = null) {
  const raw = [];
  for (const e of events) {
    if (e.isAllDay || e.id === excludeEventId) continue;
    const s = new Date(e.startTime).getTime() - bufferMs;
    const end = new Date(e.endTime).getTime() + bufferMs;
    if (end <= windowStartMs || s >= windowEndMs) continue;
    raw.push([Math.max(s, windowStartMs), Math.min(end, windowEndMs)]);
  }
  return mergeIntervals(raw);
}

/**
 * Subtracts busy intervals from [windowStartMs, windowEndMs] to produce free gaps.
 */
function subtractBusy(windowStartMs, windowEndMs, busyIntervals) {
  const gaps = [];
  let cursor = windowStartMs;
  for (const [bStart, bEnd] of busyIntervals) {
    if (bStart > cursor) gaps.push([cursor, bStart]);
    cursor = Math.max(cursor, bEnd);
  }
  if (cursor < windowEndMs) gaps.push([cursor, windowEndMs]);
  return gaps;
}

/**
 * Rounds timestamp UP to the nearest 15-minute boundary.
 */
function ceilToStep(ms, stepMs = 15 * MINUTE_MS) {
  return Math.ceil(ms / stepMs) * stepMs;
}

/**
 * Computes ranked, conflict-free time slots across a date range.
 */
export function findFreeSlots({
  events,
  preferences,
  durationMinutes = 30,
  startDate = new Date(),
  daysAhead = 5,
  preferredPeriod = null,
  excludeEventId = null,
  includeNonWorkingDays = false,
  maxResults = 18,
  respectFocusBlocks = true,
}) {
  const nowMs = Date.now();
  const durationMs = durationMinutes * MINUTE_MS;
  const effectiveBuffer = preferences.avoidBackToBack
    ? Math.max(preferences.bufferMinutes, 5)
    : preferences.bufferMinutes;
  const bufferMs = effectiveBuffer * MINUTE_MS;
  const period = preferredPeriod ?? preferences.preferredPeriod ?? 'flexible';
  const stepMs = 30 * MINUTE_MS;

  const relevantEvents = respectFocusBlocks
    ? events
    : events.filter((e) => e.kind !== 'focus');

  const candidates = [];
  const baseDay = startOfDay(startDate);

  for (let d = 0; d < daysAhead; d++) {
    const dayDate = addDays(baseDay, d);
    const isoDay = getIsoWeekday(dayDate);
    if (!includeNonWorkingDays && !preferences.workingDays.includes(isoDay)) continue;

    let windowStartMs = atMinutes(dayDate, preferences.workStartMinute).getTime();
    const windowEndMs = atMinutes(dayDate, preferences.workEndMinute).getTime();

    if (windowEndMs - windowStartMs < durationMs) continue;

    // Skip past slots for today
    if (windowStartMs < nowMs) {
      windowStartMs = ceilToStep(nowMs + 10 * MINUTE_MS, 15 * MINUTE_MS);
    }
    if (windowEndMs - windowStartMs < durationMs) continue;

    const busyRaw = getBusyIntervalsForDay(relevantEvents, dayDate, windowStartMs, windowEndMs, 0, excludeEventId);
    const busyBuffered = getBusyIntervalsForDay(
      relevantEvents,
      dayDate,
      windowStartMs,
      windowEndMs,
      bufferMs,
      excludeEventId
    );
    const gaps = subtractBusy(windowStartMs, windowEndMs, busyBuffered);

    for (const [gapStart, gapEnd] of gaps) {
      const gapLengthMin = (gapEnd - gapStart) / MINUTE_MS;
      if (gapLengthMin < durationMinutes) continue;

      for (let t = ceilToStep(gapStart, 15 * MINUTE_MS); t + durationMs <= gapEnd; t += stepMs) {
        const slotEnd = t + durationMs;
        const startDateObj = new Date(t);
        const startMinOfDay = startDateObj.getHours() * 60 + startDateObj.getMinutes();

        // Scoring rubric (0–100)
        let score = 68;
        const reasons = [];

        // Period preference
        const isMorning = startMinOfDay < 12 * 60 + 30;
        const isAfternoon = startMinOfDay >= 12 * 60 + 30 && startMinOfDay < 18 * 60;
        if (period === 'morning') {
          if (isMorning) {
            score += 18;
            reasons.push('Preferred morning');
          } else {
            score -= 10;
          }
        } else if (period === 'afternoon') {
          if (isAfternoon) {
            score += 18;
            reasons.push('Preferred afternoon');
          } else {
            score -= 10;
          }
        } else {
          score += 8;
          reasons.push('Fits schedule');
        }

        // Sooner bonus (modest so quality still wins)
        score += Math.max(0, 8 - d * 2);
        if (d === 0) reasons.push('Available today');

        // Breathing room from nearest unbuffered event
        let minGapMin = 180;
        for (const [bs, be] of busyRaw) {
          if (be <= t) minGapMin = Math.min(minGapMin, (t - be) / MINUTE_MS);
          if (bs >= slotEnd) minGapMin = Math.min(minGapMin, (bs - slotEnd) / MINUTE_MS);
        }
        if (minGapMin >= 20) {
          score += 8;
          reasons.push('Breathing room');
        } else if (minGapMin >= effectiveBuffer && effectiveBuffer > 0) {
          score += 4;
          reasons.push(`${effectiveBuffer}m buffer`);
        }

        // Clean gap bonus (doesn't leave tiny awkward 15m slivers)
        const leftoverBefore = (t - gapStart) / MINUTE_MS;
        const leftoverAfter = (gapEnd - slotEnd) / MINUTE_MS;
        if (leftoverBefore === 0 || leftoverBefore >= 30 || leftoverAfter === 0 || leftoverAfter >= 30) {
          score += 4;
        }

        // Avoid lunch dip (12:30–13:15) lightly
        if (startMinOfDay >= 12 * 60 + 30 && startMinOfDay < 13 * 60 + 15) {
          score -= 8;
        }

        candidates.push({
          id: `slot-${t}-${durationMinutes}`,
          start: new Date(t).toISOString(),
          end: new Date(slotEnd).toISOString(),
          durationMinutes,
          score: Math.max(35, Math.min(99, Math.round(score))),
          reasons: reasons.slice(0, 3),
        });
      }
    }
  }

  // Sort by highest score first, then earliest start
  candidates.sort((a, b) => {
    if (b.score !== a.score) return b.score - a.score;
    return new Date(a.start).getTime() - new Date(b.start).getTime();
  });

  // Deduplicate very dense same-day results when many slots exist
  return candidates.slice(0, maxResults);
}

/**
 * Computes total free minutes remaining inside working hours for a specific day.
 */
export function computeFreeMinutesForDay(events, preferences, dayDate) {
  const isoDay = getIsoWeekday(dayDate);
  if (!preferences.workingDays.includes(isoDay)) {
    return 0;
  }
  const windowStart = atMinutes(dayDate, preferences.workStartMinute).getTime();
  const windowEnd = atMinutes(dayDate, preferences.workEndMinute).getTime();
  const busy = getBusyIntervalsForDay(events, dayDate, windowStart, windowEnd, 0);
  const freeGaps = subtractBusy(windowStart, windowEnd, busy);
  return Math.round(freeGaps.reduce((acc, [s, e]) => acc + (e - s) / MINUTE_MS, 0));
}

/**
 * Idempotent auto focus-time block generator.
 * Scans the next `daysAhead` days and proposes focus blocks inside each enabled rule's window
 * without overlapping existing events or duplicating an already-generated block for the same rule & day.
 */
export function generateFocusBlocksPreview({
  events,
  focusRules,
  preferences,
  startDate = new Date(),
  daysAhead = 7,
  fallbackCalendarId,
}) {
  const proposed = [];
  const simulatedEvents = [...events];
  const baseDay = startOfDay(startDate);
  const bufferMs = Math.max(preferences.bufferMinutes, 0) * MINUTE_MS;

  for (const rule of focusRules) {
    if (!rule.enabled) continue;
    const durationMs = rule.dailyMinutes * MINUTE_MS;
    const targetCalendarId = rule.calendarId || fallbackCalendarId;

    for (let d = 0; d < daysAhead; d++) {
      const dayDate = addDays(baseDay, d);
      const isoDay = getIsoWeekday(dayDate);
      if (!rule.daysOfWeek.includes(isoDay)) continue;

      // Idempotency check: skip if this rule already has a focus event on this day
      const alreadyExists = simulatedEvents.some((ev) => {
        if (ev.ruleId !== rule.id) return false;
        const evDay = startOfDay(ev.startTime).getTime();
        return evDay === dayDate.getTime();
      });
      if (alreadyExists) continue;

      let winStart = atMinutes(dayDate, rule.windowStartMinute).getTime();
      const winEnd = atMinutes(dayDate, rule.windowEndMinute).getTime();

      if (d === 0 && winStart < Date.now()) {
        winStart = ceilToStep(Date.now() + 15 * MINUTE_MS, 15 * MINUTE_MS);
      }
      if (winEnd - winStart < durationMs) continue;

      const busy = getBusyIntervalsForDay(simulatedEvents, dayDate, winStart, winEnd, bufferMs);
      const gaps = subtractBusy(winStart, winEnd, busy);
      const fit = gaps.find(([s, e]) => e - s >= durationMs);
      if (!fit) continue;

      const blockStart = ceilToStep(fit[0], 15 * MINUTE_MS);
      if (blockStart + durationMs > fit[1]) continue;

      const block = {
        id: `auto-focus-${rule.id}-${dayDate.getTime()}`,
        calendarId: targetCalendarId,
        title: `Focus: ${rule.title}`,
        description: `Automatically protected focus block (${rule.dailyMinutes} min).`,
        location: 'Do Not Disturb',
        startTime: new Date(blockStart).toISOString(),
        endTime: new Date(blockStart + durationMs).toISOString(),
        kind: 'focus',
        isAllDay: false,
        ruleId: rule.id,
        guestName: '',
        guestEmail: '',
      };

      proposed.push(block);
      simulatedEvents.push(block);
    }
  }

  return proposed.sort((a, b) => new Date(a.startTime).getTime() - new Date(b.startTime).getTime());
}

/**
 * Generates open visitor slots grouped by day for the next 14 days for the Booking Preview.
 */
export function getBookingAvailability({ events, preferences, durationMinutes, daysAhead = 14 }) {
  const days = [];
  const baseDay = startOfDay(new Date());
  const durationMs = durationMinutes * MINUTE_MS;
  const bufferMs = preferences.bufferMinutes * MINUTE_MS;
  const stepMs = Math.max(durationMinutes >= 45 ? 60 : 30, 15) * MINUTE_MS;
  const nowMs = Date.now();

  for (let d = 0; d < daysAhead; d++) {
    const dayDate = addDays(baseDay, d);
    const isoDay = getIsoWeekday(dayDate);
    if (!preferences.workingDays.includes(isoDay)) continue;

    let winStart = atMinutes(dayDate, preferences.workStartMinute).getTime();
    const winEnd = atMinutes(dayDate, preferences.workEndMinute).getTime();
    if (d === 0 && winStart < nowMs) {
      winStart = ceilToStep(nowMs + 30 * MINUTE_MS, 30 * MINUTE_MS);
    }
    if (winEnd - winStart < durationMs) continue;

    const busy = getBusyIntervalsForDay(events, dayDate, winStart, winEnd, bufferMs);
    const gaps = subtractBusy(winStart, winEnd, busy);
    const slots = [];

    for (const [gStart, gEnd] of gaps) {
      for (let t = ceilToStep(gStart, 15 * MINUTE_MS); t + durationMs <= gEnd; t += stepMs) {
        slots.push({
          start: new Date(t).toISOString(),
          end: new Date(t + durationMs).toISOString(),
        });
      }
    }

    if (slots.length > 0) {
      days.push({
        date: dayDate.toISOString(),
        slots,
      });
    }
  }

  return days;
}
