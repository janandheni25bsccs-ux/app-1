import { AlertTriangle, CheckCircle2, MoveRight, Trash2 } from 'lucide-react';
import { useCalendar } from '../../context/CalendarContext.jsx';
import {
  durationMinutesBetween,
  formatShortDate,
  formatTime,
} from '../../services/dateUtils.js';
import { findFreeSlots } from '../../services/schedulingEngine.js';
import { Badge } from '../common/Badge.jsx';
import { Button } from '../common/Button.jsx';
import { EmptyState } from '../common/EmptyState.jsx';
import { Modal } from '../common/Modal.jsx';

export function ConflictResolutionModal({ open, onClose }) {
  const {
    conflicts,
    events,
    calendarMap,
    preferences,
    updateEvent,
    deleteEvent,
    showToast,
  } = useCalendar();

  const moveToNextSlot = (ev) => {
    const duration = Math.max(15, durationMinutesBetween(ev.startTime, ev.endTime));
    const alternatives = findFreeSlots({
      events,
      preferences,
      durationMinutes: duration,
      startDate: new Date(ev.startTime),
      daysAhead: 5,
      excludeEventId: ev.id,
      maxResults: 1,
    });
    if (!alternatives.length) {
      showToast('No free slot found within the next 5 days.', { tone: 'danger' });
      return;
    }
    const next = alternatives[0];
    updateEvent(
      ev.id,
      { startTime: next.start, endTime: next.end },
      { silent: true }
    );
    showToast(
      `Moved "${ev.title}" to ${formatShortDate(next.start)} at ${formatTime(next.start)}`,
      { tone: 'success' }
    );
  };

  return (
    <Modal
      open={open}
      onClose={onClose}
      size="lg"
      title="Conflict Resolution"
      subtitle="Compare overlapping events side by side and resolve them in one click."
      footer={
        <Button variant="primary" onClick={onClose}>
          Done
        </Button>
      }
    >
      {conflicts.length === 0 ? (
        <EmptyState
          icon={CheckCircle2}
          title="All clear — zero double bookings!"
          description="Your visible calendars have no overlapping events right now."
        />
      ) : (
        <div className="stack-md">
          {conflicts.map((pair) => {
            const renderEventBox = (ev) => {
              const cal = calendarMap[ev.calendarId];
              const color = cal?.color || '#3B5BDB';
              return (
                <div className="conflict-event-box" style={{ borderLeftColor: color }}>
                  <div className="fw-700">{ev.title}</div>
                  <div className="text-xs muted">
                    {formatShortDate(ev.startTime)} · {formatTime(ev.startTime)} – {formatTime(ev.endTime)}
                  </div>
                  <div className="text-xs" style={{ color }}>
                    {cal?.name || 'Calendar'}
                  </div>
                  <div className="row-wrap" style={{ marginTop: 6 }}>
                    <Button size="sm" variant="soft" onClick={() => moveToNextSlot(ev)}>
                      <MoveRight size={13} />
                      Auto-move
                    </Button>
                    <Button size="sm" variant="ghost" onClick={() => deleteEvent(ev.id)}>
                      <Trash2 size={13} />
                      Delete
                    </Button>
                  </div>
                </div>
              );
            };

            return (
              <div key={pair.id} className="conflict-pair">
                <div className="row-between">
                  <div className="row" style={{ gap: 7 }}>
                    <AlertTriangle size={16} style={{ color: 'var(--danger)' }} />
                    <span className="text-sm fw-700">
                      Overlap on {formatShortDate(pair.overlapStart)}
                    </span>
                  </div>
                  <Badge tone="danger">
                    {pair.overlapMinutes}m overlap · {formatTime(pair.overlapStart)}–{formatTime(pair.overlapEnd)}
                  </Badge>
                </div>

                <div className="conflict-events">
                  {renderEventBox(pair.first)}
                  {renderEventBox(pair.second)}
                </div>
              </div>
            );
          })}
        </div>
      )}
    </Modal>
  );
}
