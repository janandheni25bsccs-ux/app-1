import { DAYS_OF_WEEK } from '../../models/constants.js';
import {
  eventOccursOnDay,
  formatTime,
  getMonthGridDates,
  isSameDay,
  isToday,
} from '../../services/dateUtils.js';

export function MonthGrid({
  monthDate,
  selectedDate,
  events,
  calendarMap,
  conflictingEventIds,
  onSelectDate,
  onEventClick,
}) {
  const days = getMonthGridDates(monthDate);
  const currentMonth = monthDate.getMonth();

  return (
    <div className="card">
      <div className="month-weekdays">
        {DAYS_OF_WEEK.map((d) => (
          <div key={d.id} className="month-weekday">
            {d.short}
          </div>
        ))}
      </div>

      <div className="month-grid">
        {days.map((day) => {
          const dayEvents = events.filter((e) => eventOccursOnDay(e, day));
          const otherMonth = day.getMonth() !== currentMonth;
          const selected = isSameDay(day, selectedDate);
          const today = isToday(day);
          const maxVisible = 3;
          const overflow = dayEvents.length - maxVisible;

          return (
            <div
              key={day.toISOString()}
              className={`month-cell ${otherMonth ? 'other-month' : ''} ${selected ? 'selected' : ''}`}
              onClick={() => onSelectDate(day)}
            >
              <div className="row-between" style={{ alignItems: 'center' }}>
                <span className={`month-day-num ${today ? 'today' : ''}`}>{day.getDate()}</span>
                {dayEvents.some((e) => conflictingEventIds.has(e.id)) && (
                  <span
                    title="Has scheduling conflict"
                    style={{
                      width: 7,
                      height: 7,
                      borderRadius: 99,
                      background: 'var(--danger)',
                    }}
                  />
                )}
              </div>

              {dayEvents.slice(0, maxVisible).map((ev) => {
                const color = calendarMap[ev.calendarId]?.color || '#3B5BDB';
                const conflict = conflictingEventIds.has(ev.id);
                return (
                  <button
                    key={ev.id}
                    type="button"
                    className={`month-event-pill ${conflict ? 'conflict' : ''}`}
                    style={{
                      border: 'none',
                      borderLeft: `3px solid ${conflict ? 'var(--danger)' : color}`,
                      textAlign: 'left',
                      width: '100%',
                    }}
                    onClick={(e) => {
                      e.stopPropagation();
                      onEventClick(ev);
                    }}
                    title={`${ev.title} (${formatTime(ev.startTime)})`}
                  >
                    <span style={{ overflow: 'hidden', textOverflow: 'ellipsis' }}>
                      {ev.title}
                    </span>
                  </button>
                );
              })}

              {overflow > 0 && <span className="month-more">+{overflow} more</span>}
            </div>
          );
        })}
      </div>
    </div>
  );
}
