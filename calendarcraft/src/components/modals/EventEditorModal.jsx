import { useEffect, useMemo, useState } from 'react';
import { AlertTriangle, CheckCircle2, Sparkles, Trash2 } from 'lucide-react';
import { useCalendar } from '../../context/CalendarContext.jsx';
import { EVENT_KINDS } from '../../models/constants.js';
import {
  formatShortDate,
  formatTime,
  parseDateAndTime,
  toDateInputValue,
  toTimeInputValue,
} from '../../services/dateUtils.js';
import { findCandidateConflicts, findFreeSlots } from '../../services/schedulingEngine.js';
import { Button } from '../common/Button.jsx';
import { Modal } from '../common/Modal.jsx';

export function EventEditorModal({ open, event, initialStart, onClose }) {
  const {
    calendars,
    events,
    defaultCalendarId,
    preferences,
    addEvent,
    updateEvent,
    deleteEvent,
  } = useCalendar();

  const isEditing = Boolean(event?.id);

  const [title, setTitle] = useState('');
  const [calendarId, setCalendarId] = useState(defaultCalendarId);
  const [kind, setKind] = useState('meeting');
  const [dateStr, setDateStr] = useState('');
  const [startTimeStr, setStartTimeStr] = useState('10:00');
  const [endTimeStr, setEndTimeStr] = useState('10:30');
  const [location, setLocation] = useState('');
  const [description, setDescription] = useState('');
  const [isAllDay, setIsAllDay] = useState(false);
  const [error, setError] = useState('');

  useEffect(() => {
    if (!open) return;
    setError('');
    if (event?.id) {
      const s = new Date(event.startTime);
      const e = new Date(event.endTime);
      setTitle(event.title || '');
      setCalendarId(event.calendarId || defaultCalendarId);
      setKind(event.kind || 'meeting');
      setDateStr(toDateInputValue(s));
      setStartTimeStr(toTimeInputValue(s));
      setEndTimeStr(toTimeInputValue(e));
      setLocation(event.location || '');
      setDescription(event.description || '');
      setIsAllDay(Boolean(event.isAllDay));
    } else {
      const base = initialStart ? new Date(initialStart) : new Date();
      if (!initialStart) {
        const roundedMin = Math.ceil(base.getMinutes() / 30) * 30;
        base.setMinutes(roundedMin, 0, 0);
      }
      const end = new Date(base.getTime() + 30 * 60000);
      setTitle('');
      setCalendarId(defaultCalendarId);
      setKind('meeting');
      setDateStr(toDateInputValue(base));
      setStartTimeStr(toTimeInputValue(base));
      setEndTimeStr(toTimeInputValue(end));
      setLocation('');
      setDescription('');
      setIsAllDay(false);
    }
  }, [open, event, initialStart, defaultCalendarId]);

  const candidateRange = useMemo(() => {
    if (!dateStr || !startTimeStr || !endTimeStr) return null;
    const start = isAllDay
      ? parseDateAndTime(dateStr, '00:00')
      : parseDateAndTime(dateStr, startTimeStr);
    const end = isAllDay
      ? parseDateAndTime(dateStr, '23:59')
      : parseDateAndTime(dateStr, endTimeStr);
    return { start, end };
  }, [dateStr, startTimeStr, endTimeStr, isAllDay]);

  const durationMinutes = useMemo(() => {
    if (!candidateRange) return 30;
    return Math.max(15, Math.round((candidateRange.end - candidateRange.start) / 60000));
  }, [candidateRange]);

  const liveConflicts = useMemo(() => {
    if (!candidateRange || isAllDay || candidateRange.end <= candidateRange.start) return [];
    return findCandidateConflicts(
      events,
      candidateRange.start.toISOString(),
      candidateRange.end.toISOString(),
      event?.id || null
    );
  }, [candidateRange, isAllDay, events, event]);

  const suggestions = useMemo(() => {
    if (!liveConflicts.length || !candidateRange) return [];
    return findFreeSlots({
      events,
      preferences,
      durationMinutes,
      startDate: candidateRange.start,
      daysAhead: 3,
      excludeEventId: event?.id || null,
      maxResults: 3,
    });
  }, [liveConflicts, candidateRange, events, preferences, durationMinutes, event]);

  const applySuggestion = (slot) => {
    const s = new Date(slot.start);
    const e = new Date(slot.end);
    setDateStr(toDateInputValue(s));
    setStartTimeStr(toTimeInputValue(s));
    setEndTimeStr(toTimeInputValue(e));
    setError('');
  };

  const handleSubmit = (e) => {
    e.preventDefault();
    if (!title.trim()) {
      setError('Please enter an event title.');
      return;
    }
    if (!candidateRange || (!isAllDay && candidateRange.end <= candidateRange.start)) {
      setError('End time must be after start time.');
      return;
    }

    const payload = {
      title: title.trim(),
      calendarId,
      kind,
      location: location.trim(),
      description: description.trim(),
      isAllDay,
      startTime: candidateRange.start.toISOString(),
      endTime: candidateRange.end.toISOString(),
    };

    if (isEditing) {
      updateEvent(event.id, payload);
    } else {
      addEvent(payload);
    }
    onClose();
  };

  const handleDelete = () => {
    if (!event?.id) return;
    deleteEvent(event.id);
    onClose();
  };

  return (
    <Modal
      open={open}
      onClose={onClose}
      title={isEditing ? 'Edit Event' : 'New Event'}
      subtitle="Live conflict detection checks all calendars before you save."
      footerSpread={isEditing}
      footer={
        <>
          {isEditing && (
            <Button variant="danger-soft" onClick={handleDelete}>
              <Trash2 size={15} />
              Delete
            </Button>
          )}
          <div className="row">
            <Button variant="secondary" onClick={onClose}>
              Cancel
            </Button>
            <Button variant="primary" type="submit" form="event-editor-form">
              {isEditing ? 'Save Changes' : liveConflicts.length > 0 ? 'Schedule Anyway' : 'Save Event'}
            </Button>
          </div>
        </>
      }
    >
      <form id="event-editor-form" className="stack-md" onSubmit={handleSubmit}>
        <div className="form-grid">
          <div className="field field-full">
            <label className="field-label" htmlFor="evt-title">
              Title
            </label>
            <input
              id="evt-title"
              className="input"
              placeholder="e.g. Design Review Sync"
              value={title}
              onChange={(e) => {
                setTitle(e.target.value);
                if (error) setError('');
              }}
              autoFocus
            />
          </div>

          <div className="field">
            <label className="field-label" htmlFor="evt-cal">
              Calendar
            </label>
            <select
              id="evt-cal"
              className="select"
              value={calendarId}
              onChange={(e) => setCalendarId(e.target.value)}
            >
              {calendars.map((c) => (
                <option key={c.id} value={c.id}>
                  {c.name}
                </option>
              ))}
            </select>
          </div>

          <div className="field">
            <label className="field-label" htmlFor="evt-kind">
              Type
            </label>
            <select
              id="evt-kind"
              className="select"
              value={kind}
              onChange={(e) => setKind(e.target.value)}
            >
              {EVENT_KINDS.map((k) => (
                <option key={k.id} value={k.id}>
                  {k.label}
                </option>
              ))}
            </select>
          </div>

          <div className="field">
            <label className="field-label" htmlFor="evt-date">
              Date
            </label>
            <input
              id="evt-date"
              type="date"
              className="input"
              value={dateStr}
              onChange={(e) => setDateStr(e.target.value)}
            />
          </div>

          <div className="field" style={{ justifyContent: 'flex-end' }}>
            <label className="row" style={{ cursor: 'pointer', padding: '9px 0' }}>
              <input
                type="checkbox"
                checked={isAllDay}
                onChange={(e) => setIsAllDay(e.target.checked)}
              />
              <span className="text-sm fw-600">All-day event</span>
            </label>
          </div>

          {!isAllDay && (
            <>
              <div className="field">
                <label className="field-label" htmlFor="evt-start">
                  Start time
                </label>
                <input
                  id="evt-start"
                  type="time"
                  className="input"
                  value={startTimeStr}
                  onChange={(e) => setStartTimeStr(e.target.value)}
                />
              </div>
              <div className="field">
                <label className="field-label" htmlFor="evt-end">
                  End time
                </label>
                <input
                  id="evt-end"
                  type="time"
                  className="input"
                  value={endTimeStr}
                  onChange={(e) => setEndTimeStr(e.target.value)}
                />
              </div>
            </>
          )}

          <div className="field field-full">
            <label className="field-label" htmlFor="evt-loc">
              Location / Link
            </label>
            <input
              id="evt-loc"
              className="input"
              placeholder="Google Meet, Conference Room B, Phone..."
              value={location}
              onChange={(e) => setLocation(e.target.value)}
            />
          </div>

          <div className="field field-full">
            <label className="field-label" htmlFor="evt-desc">
              Notes
            </label>
            <textarea
              id="evt-desc"
              className="textarea"
              placeholder="Agenda or details..."
              value={description}
              onChange={(e) => setDescription(e.target.value)}
            />
          </div>
        </div>

        {/* Real-time double-booking alert */}
        {!isAllDay && candidateRange && candidateRange.end > candidateRange.start && (
          liveConflicts.length > 0 ? (
            <div className="banner banner-danger" style={{ flexDirection: 'column', alignItems: 'stretch', gap: 10 }}>
              <div className="row" style={{ gap: 8 }}>
                <AlertTriangle size={17} style={{ color: 'var(--danger)', flexShrink: 0 }} />
                <div className="text-sm fw-700">
                  Overlaps with {liveConflicts.map((c) => `"${c.title}"`).join(', ')}
                </div>
              </div>
              {suggestions.length > 0 && (
                <div className="stack-sm" style={{ gap: 6 }}>
                  <span className="text-xs muted fw-600">
                    Nearest conflict-free alternatives (one tap to apply):
                  </span>
                  <div className="row-wrap">
                    {suggestions.map((slot) => (
                      <button
                        key={slot.id}
                        type="button"
                        className="chip"
                        onClick={() => applySuggestion(slot)}
                        style={{ background: 'var(--bg-elevated)' }}
                      >
                        <Sparkles size={12} style={{ verticalAlign: -2, marginRight: 4, color: 'var(--primary)' }} />
                        {formatShortDate(slot.start)}, {formatTime(slot.start)}
                      </button>
                    ))}
                  </div>
                </div>
              )}
            </div>
          ) : (
            <div className="banner banner-emerald" style={{ padding: '10px 14px' }}>
              <div className="row text-sm fw-600" style={{ color: 'var(--emerald)' }}>
                <CheckCircle2 size={16} />
                No scheduling conflicts detected across your calendars.
              </div>
            </div>
          )
        )}

        {error && (
          <div className="text-sm fw-600" style={{ color: 'var(--danger)' }}>
            {error}
          </div>
        )}
      </form>
    </Modal>
  );
}
