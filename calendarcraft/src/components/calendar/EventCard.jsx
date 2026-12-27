import { AlertTriangle, Calendar, MapPin, Target, User } from 'lucide-react';
import { durationMinutesBetween, formatDuration, formatTime } from '../../services/dateUtils.js';
import { Badge } from '../common/Badge.jsx';

export function EventCard({ event, calendar, hasConflict = false, onClick }) {
  const color = calendar?.color || '#3B5BDB';
  const duration = durationMinutesBetween(event.startTime, event.endTime);

  const kindBadge =
    event.kind === 'focus' ? (
      <Badge tone="violet">
        <Target size={11} /> Focus
      </Badge>
    ) : event.kind === 'booking' ? (
      <Badge tone="emerald">
        <User size={11} /> Booking
      </Badge>
    ) : null;

  return (
    <div
      className={`event-card ${hasConflict ? 'has-conflict' : ''}`}
      onClick={() => onClick?.(event)}
      role="button"
      tabIndex={0}
      onKeyDown={(e) => {
        if (e.key === 'Enter' || e.key === ' ') {
          e.preventDefault();
          onClick?.(event);
        }
      }}
    >
      <div className="event-accent" style={{ background: hasConflict ? 'var(--danger)' : color }} />

      <div className="event-time-col">
        {event.isAllDay ? (
          <span className="event-time-start">All day</span>
        ) : (
          <>
            <span className="event-time-start">{formatTime(event.startTime)}</span>
            <span className="event-time-end">
              {formatTime(event.endTime)} · {formatDuration(duration)}
            </span>
          </>
        )}
      </div>

      <div className="event-main">
        <div className="row-wrap" style={{ gap: 7 }}>
          <span className="event-title">{event.title}</span>
          {hasConflict && (
            <Badge tone="danger">
              <AlertTriangle size={11} /> Conflict
            </Badge>
          )}
          {kindBadge}
        </div>

        <div className="event-meta">
          <span className="event-meta-item">
            <span className="source-dot" style={{ background: color, width: 8, height: 8 }} />
            {calendar?.name || 'Calendar'}
          </span>
          {event.location && (
            <span className="event-meta-item">
              <MapPin size={12} /> {event.location}
            </span>
          )}
          {event.guestName && (
            <span className="event-meta-item">
              <Calendar size={12} /> {event.guestName}
            </span>
          )}
        </div>
      </div>
    </div>
  );
}
