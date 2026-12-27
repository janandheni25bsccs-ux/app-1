import { Check, Pencil } from 'lucide-react';
import { useCalendar } from '../../context/CalendarContext.jsx';

export function CalendarSourceList({ onEditCalendar, compact = false }) {
  const { calendars, events, toggleCalendarVisibility } = useCalendar();

  return (
    <div className="stack-sm" style={{ gap: compact ? 2 : 6 }}>
      {calendars.map((cal) => {
        const count = events.filter((e) => e.calendarId === cal.id).length;
        return (
          <div key={cal.id} className="source-item">
            <button
              type="button"
              className="source-check"
              style={{
                borderColor: cal.color,
                background: cal.isVisible ? cal.color : 'transparent',
              }}
              onClick={() => toggleCalendarVisibility(cal.id)}
              aria-label={`${cal.isVisible ? 'Hide' : 'Show'} ${cal.name} calendar`}
              aria-pressed={cal.isVisible}
            >
              {cal.isVisible && <Check size={11} strokeWidth={3} />}
            </button>
            <button
              type="button"
              className="source-name"
              style={{
                background: 'transparent',
                border: 'none',
                textAlign: 'left',
                padding: 0,
                opacity: cal.isVisible ? 1 : 0.55,
              }}
              onClick={() => toggleCalendarVisibility(cal.id)}
            >
              {cal.name}
            </button>
            {!compact && (
              <span className="badge badge-neutral" style={{ fontSize: 10.5, padding: '1px 6px' }}>
                {count}
              </span>
            )}
            <button
              type="button"
              className="btn btn-ghost btn-sm btn-icon"
              style={{ width: 24, height: 24, padding: 2 }}
              onClick={() => onEditCalendar(cal)}
              aria-label={`Edit ${cal.name}`}
              title={`Edit ${cal.name}`}
            >
              <Pencil size={12} />
            </button>
          </div>
        );
      })}
    </div>
  );
}
