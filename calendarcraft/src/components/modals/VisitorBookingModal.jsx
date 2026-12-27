import { useEffect, useMemo, useState } from 'react';
import { CalendarCheck2, CheckCircle2, Clock } from 'lucide-react';
import { useCalendar } from '../../context/CalendarContext.jsx';
import { formatShortDate, formatTime } from '../../services/dateUtils.js';
import { getBookingAvailability } from '../../services/schedulingEngine.js';
import { Badge } from '../common/Badge.jsx';
import { Button } from '../common/Button.jsx';
import { EmptyState } from '../common/EmptyState.jsx';
import { Modal } from '../common/Modal.jsx';

export function VisitorBookingModal({ open, bookingType, onClose }) {
  const { events, preferences, defaultCalendarId, addEvent, showToast } = useCalendar();

  const [selectedDayIndex, setSelectedDayIndex] = useState(0);
  const [selectedSlot, setSelectedSlot] = useState(null);
  const [guestName, setGuestName] = useState('');
  const [guestEmail, setGuestEmail] = useState('');
  const [notes, setNotes] = useState('');
  const [confirmed, setConfirmed] = useState(null);
  const [error, setError] = useState('');

  useEffect(() => {
    if (!open) return;
    setSelectedDayIndex(0);
    setSelectedSlot(null);
    setGuestName('');
    setGuestEmail('');
    setNotes('');
    setConfirmed(null);
    setError('');
  }, [open, bookingType]);

  const availability = useMemo(() => {
    if (!bookingType) return [];
    return getBookingAvailability({
      events,
      preferences,
      durationMinutes: bookingType.durationMinutes,
      daysAhead: 14,
    });
  }, [bookingType, events, preferences]);

  const currentDay = availability[selectedDayIndex] || null;

  const handleConfirm = (e) => {
    e.preventDefault();
    if (!selectedSlot) {
      setError('Pick an available time slot first.');
      return;
    }
    if (!guestName.trim()) {
      setError('Please enter the visitor name.');
      return;
    }
    const created = addEvent(
      {
        calendarId: defaultCalendarId,
        title: `${bookingType.name} with ${guestName.trim()}`,
        description: notes.trim() || bookingType.description,
        location: 'Google Meet (Auto-link)',
        startTime: selectedSlot.start,
        endTime: selectedSlot.end,
        kind: 'booking',
        guestName: guestName.trim(),
        guestEmail: guestEmail.trim(),
      },
      { silent: true }
    );
    setConfirmed(created);
    showToast('Test booking added to your calendar!', { tone: 'success' });
  };

  if (!bookingType) return null;

  return (
    <Modal
      open={open}
      onClose={onClose}
      size="lg"
      title={`Booking Preview · ${bookingType.name}`}
      subtitle="Simulates what visitors see when opening your shared CalendarCraft link."
      footer={
        confirmed ? (
          <Button variant="primary" onClick={onClose}>
            Done
          </Button>
        ) : (
          <>
            <Button variant="secondary" onClick={onClose}>
              Close
            </Button>
            <Button
              variant="primary"
              type="submit"
              form="visitor-booking-form"
              disabled={!selectedSlot}
            >
              <CalendarCheck2 size={15} />
              Confirm Test Booking
            </Button>
          </>
        )
      }
    >
      {confirmed ? (
        <EmptyState
          icon={CheckCircle2}
          title="Booking confirmed!"
          description={`"${confirmed.title}" is now scheduled for ${formatShortDate(confirmed.startTime)} at ${formatTime(confirmed.startTime)} — conflict-free with your calendars.`}
        />
      ) : availability.length === 0 ? (
        <EmptyState
          icon={Clock}
          title="No open slots available"
          description="Try widening your working hours in Preferences or clearing a few calendar blocks."
        />
      ) : (
        <div className="visitor-grid">
          <div className="stack-sm">
            <div className="card card-padded" style={{ borderTop: `4px solid ${bookingType.color}` }}>
              <div className="text-xs muted fw-700">{preferences.displayName}</div>
              <div className="fw-700" style={{ fontSize: 16, marginTop: 3 }}>
                {bookingType.name}
              </div>
              <div className="row" style={{ marginTop: 8 }}>
                <Badge tone="primary">
                  <Clock size={11} /> {bookingType.durationMinutes} min
                </Badge>
              </div>
              <p className="text-xs muted" style={{ marginTop: 10 }}>
                {bookingType.description || 'Pick a date and available time slot.'}
              </p>
            </div>

            <div className="text-xs muted fw-700" style={{ marginTop: 6, paddingLeft: 2 }}>
              Choose a day
            </div>
            <div className="stack-sm" style={{ gap: 4, maxHeight: 260, overflowY: 'auto' }}>
              {availability.map((day, idx) => (
                <button
                  key={day.date}
                  type="button"
                  className={`btn btn-sm ${idx === selectedDayIndex ? 'btn-primary' : 'btn-secondary'}`}
                  style={{ justifyContent: 'space-between' }}
                  onClick={() => {
                    setSelectedDayIndex(idx);
                    setSelectedSlot(null);
                  }}
                >
                  <span>{formatShortDate(day.date)}</span>
                  <span style={{ opacity: 0.8 }}>{day.slots.length} open</span>
                </button>
              ))}
            </div>
          </div>

          <form id="visitor-booking-form" className="stack-md" onSubmit={handleConfirm}>
            <div>
              <div className="text-sm fw-700" style={{ marginBottom: 8 }}>
                Available times · {currentDay ? formatShortDate(currentDay.date) : ''}
              </div>
              <div className="visitor-slots">
                {currentDay?.slots.slice(0, 18).map((slot) => {
                  const isSelected = selectedSlot?.start === slot.start;
                  return (
                    <button
                      key={slot.start}
                      type="button"
                      className={`visitor-slot-btn ${isSelected ? 'selected' : ''}`}
                      onClick={() => {
                        setSelectedSlot(slot);
                        if (error) setError('');
                      }}
                    >
                      {formatTime(slot.start)}
                    </button>
                  );
                })}
              </div>
            </div>

            <div className="form-grid" style={{ paddingTop: 12, borderTop: '1px solid var(--border)' }}>
              <div className="field">
                <label className="field-label" htmlFor="vis-name">
                  Your name
                </label>
                <input
                  id="vis-name"
                  className="input"
                  placeholder="Sam Patel"
                  value={guestName}
                  onChange={(e) => setGuestName(e.target.value)}
                />
              </div>
              <div className="field">
                <label className="field-label" htmlFor="vis-email">
                  Email (optional)
                </label>
                <input
                  id="vis-email"
                  type="email"
                  className="input"
                  placeholder="sam@company.com"
                  value={guestEmail}
                  onChange={(e) => setGuestEmail(e.target.value)}
                />
              </div>
              <div className="field field-full">
                <label className="field-label" htmlFor="vis-notes">
                  Notes (optional)
                </label>
                <input
                  id="vis-notes"
                  className="input"
                  placeholder="Topics to cover..."
                  value={notes}
                  onChange={(e) => setNotes(e.target.value)}
                />
              </div>
            </div>

            {error && (
              <p className="text-sm fw-600" style={{ color: 'var(--danger)' }}>
                {error}
              </p>
            )}
          </form>
        </div>
      )}
    </Modal>
  );
}
