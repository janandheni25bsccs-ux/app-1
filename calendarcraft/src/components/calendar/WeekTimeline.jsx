import {
  addDays,
  atMinutes,
  eventOccursOnDay,
  formatDayName,
  formatTime,
  getMinutesOfDay,
  isToday,
  startOfWeek,
} from '../../services/dateUtils.js';

const START_HOUR = 7;
const END_HOUR = 21;
const HOUR_HEIGHT = 56;

export function WeekTimeline({
  anchorDate,
  events,
  calendarMap,
  conflictingEventIds,
  onSelectSlot,
  onEventClick,
}) {
  const weekStart = startOfWeek(anchorDate);
  const days = Array.from({ length: 7 }, (_, i) => addDays(weekStart, i));
  const hours = Array.from({ length: END_HOUR - START_HOUR }, (_, i) => START_HOUR + i);

  const handleColClick = (day, e) => {
    const rect = e.currentTarget.getBoundingClientRect();
    const offsetY = Math.max(0, e.clientY - rect.top);
    const clickedHour = START_HOUR + offsetY / HOUR_HEIGHT;
    const roundedMinutes = Math.floor((clickedHour * 60) / 30) * 30;
    const start = atMinutes(day, roundedMinutes);
    onSelectSlot?.(start);
  };

  return (
    <div className="card week-scroll">
      <div className="week-grid">
        <div className="week-header">
          <div />
          {days.map((day) => (
            <div
              key={day.toISOString()}
              className={`week-header-cell ${isToday(day) ? 'today' : ''}`}
              onClick={() => onSelectSlot?.(atMinutes(day, 9 * 60))}
            >
              <div className="week-header-dow">{formatDayName(day)}</div>
              <div className="week-header-num">{day.getDate()}</div>
            </div>
          ))}
        </div>

        <div className="week-body">
          <div className="week-time-col">
            {hours.map((h) => (
              <div key={h} className="week-hour-label">
                {h === 12 ? '12 PM' : h > 12 ? `${h - 12} PM` : `${h} AM`}
              </div>
            ))}
          </div>

          {days.map((day) => {
            const dayEvents = events.filter((e) => !e.isAllDay && eventOccursOnDay(e, day));

            return (
              <div
                key={day.toISOString()}
                className="week-day-col"
                style={{ height: hours.length * HOUR_HEIGHT }}
                onClick={(e) => handleColClick(day, e)}
                title="Click an open time to schedule an event"
              >
                {dayEvents.map((ev, idx) => {
                  const sMin = Math.max(START_HOUR * 60, getMinutesOfDay(ev.startTime));
                  const eMin = Math.min(END_HOUR * 60, getMinutesOfDay(ev.endTime));
                  if (eMin <= sMin) return null;

                  const top = ((sMin - START_HOUR * 60) / 60) * HOUR_HEIGHT;
                  const height = Math.max(24, ((eMin - sMin) / 60) * HOUR_HEIGHT);
                  const color = calendarMap[ev.calendarId]?.color || '#3B5BDB';
                  const conflict = conflictingEventIds.has(ev.id);

                  // Slight horizontal split if overlapping another event on same day
                  const overlapGroup = dayEvents.filter((other) => {
                    if (other.id === ev.id) return false;
                    return (
                      new Date(other.startTime).getTime() < new Date(ev.endTime).getTime() &&
                      new Date(other.endTime).getTime() > new Date(ev.startTime).getTime()
                    );
                  });
                  const hasOverlap = overlapGroup.length > 0;
                  const slotIdx = hasOverlap
                    ? dayEvents.filter((o) =>
                        o.id === ev.id || overlapGroup.some((g) => g.id === o.id)
                      ).findIndex((o) => o.id === ev.id)
                    : 0;
                  const count = hasOverlap ? overlapGroup.length + 1 : 1;

                  const widthPct = 100 / count;
                  const leftPct = slotIdx * widthPct;

                  return (
                    <div
                      key={ev.id}
                      className={`week-event-block ${conflict ? 'conflict' : ''}`}
                      style={{
                        top,
                        height,
                        left: `calc(${leftPct}% + 2px)`,
                        width: `calc(${widthPct}% - 4px)`,
                        borderLeftColor: conflict ? 'var(--danger)' : color,
                        background: `color-mix(in srgb, ${color} 15%, var(--bg-elevated))`,
                        zIndex: 2 + idx,
                      }}
                      onClick={(e) => {
                        e.stopPropagation();
                        onEventClick(ev);
                      }}
                    >
                      <div className="fw-700" style={{ whiteSpace: 'nowrap', overflow: 'hidden', textOverflow: 'ellipsis' }}>
                        {ev.title}
                      </div>
                      {height >= 38 && (
                        <div className="muted" style={{ fontSize: 10 }}>
                          {formatTime(ev.startTime)}
                        </div>
                      )}
                    </div>
                  );
                })}
              </div>
            );
          })}
        </div>
      </div>
    </div>
  );
}
