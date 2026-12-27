import { useEffect, useState } from 'react';
import { Trash2 } from 'lucide-react';
import { useCalendar } from '../../context/CalendarContext.jsx';
import { DAYS_OF_WEEK } from '../../models/constants.js';
import { minutesToTimeString, timeStringToMinutes } from '../../services/dateUtils.js';
import { Button } from '../common/Button.jsx';
import { Modal } from '../common/Modal.jsx';

export function FocusRuleModal({ open, rule, onClose }) {
  const { calendars, defaultCalendarId, addFocusRule, updateFocusRule, deleteFocusRule } =
    useCalendar();
  const isEditing = Boolean(rule?.id);

  const [title, setTitle] = useState('Deep Work');
  const [dailyMinutes, setDailyMinutes] = useState(90);
  const [windowStart, setWindowStart] = useState('09:00');
  const [windowEnd, setWindowEnd] = useState('12:30');
  const [daysOfWeek, setDaysOfWeek] = useState([1, 2, 3, 4, 5]);
  const [calendarId, setCalendarId] = useState(defaultCalendarId);
  const [error, setError] = useState('');

  useEffect(() => {
    if (!open) return;
    setError('');
    if (rule?.id) {
      setTitle(rule.title);
      setDailyMinutes(rule.dailyMinutes);
      setWindowStart(minutesToTimeString(rule.windowStartMinute));
      setWindowEnd(minutesToTimeString(rule.windowEndMinute));
      setDaysOfWeek(rule.daysOfWeek || [1, 2, 3, 4, 5]);
      setCalendarId(rule.calendarId || defaultCalendarId);
    } else {
      setTitle('');
      setDailyMinutes(60);
      setWindowStart('09:00');
      setWindowEnd('12:00');
      setDaysOfWeek([1, 2, 3, 4, 5]);
      setCalendarId(defaultCalendarId);
    }
  }, [open, rule, defaultCalendarId]);

  const toggleDay = (dayId) => {
    setDaysOfWeek((prev) =>
      prev.includes(dayId) ? prev.filter((d) => d !== dayId) : [...prev, dayId].sort()
    );
  };

  const handleSubmit = (e) => {
    e.preventDefault();
    if (!title.trim()) {
      setError('Rule title is required.');
      return;
    }
    const startMin = timeStringToMinutes(windowStart);
    const endMin = timeStringToMinutes(windowEnd);
    if (endMin - startMin < dailyMinutes) {
      setError('Preferred window must be at least as long as the focus duration.');
      return;
    }
    if (!daysOfWeek.length) {
      setError('Choose at least one active day.');
      return;
    }

    const payload = {
      title: title.trim(),
      dailyMinutes: Number(dailyMinutes),
      windowStartMinute: startMin,
      windowEndMinute: endMin,
      daysOfWeek,
      calendarId,
      enabled: rule?.enabled ?? true,
    };

    if (isEditing) {
      updateFocusRule(rule.id, payload);
    } else {
      addFocusRule(payload);
    }
    onClose();
  };

  return (
    <Modal
      open={open}
      onClose={onClose}
      title={isEditing ? 'Edit Focus Rule' : 'New Focus Rule'}
      subtitle="CalendarCraft will find open gaps inside this window and protect them."
      footerSpread={isEditing}
      footer={
        <>
          {isEditing && (
            <Button
              variant="danger-soft"
              onClick={() => {
                deleteFocusRule(rule.id);
                onClose();
              }}
            >
              <Trash2 size={15} />
              Delete
            </Button>
          )}
          <div className="row">
            <Button variant="secondary" onClick={onClose}>
              Cancel
            </Button>
            <Button variant="primary" type="submit" form="focus-rule-form">
              {isEditing ? 'Save Rule' : 'Create Rule'}
            </Button>
          </div>
        </>
      }
    >
      <form id="focus-rule-form" className="stack-md" onSubmit={handleSubmit}>
        <div className="form-grid">
          <div className="field field-full">
            <label className="field-label" htmlFor="fr-title">
              Rule title
            </label>
            <input
              id="fr-title"
              className="input"
              placeholder="e.g. Deep Work, Writing Time, Study Block"
              value={title}
              onChange={(e) => {
                setTitle(e.target.value);
                if (error) setError('');
              }}
              autoFocus
            />
          </div>

          <div className="field">
            <label className="field-label" htmlFor="fr-dur">
              Block duration
            </label>
            <select
              id="fr-dur"
              className="select"
              value={dailyMinutes}
              onChange={(e) => setDailyMinutes(Number(e.target.value))}
            >
              {[30, 45, 60, 90, 120, 150].map((m) => (
                <option key={m} value={m}>
                  {m} minutes
                </option>
              ))}
            </select>
          </div>

          <div className="field">
            <label className="field-label" htmlFor="fr-cal">
              Target calendar
            </label>
            <select
              id="fr-cal"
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
            <label className="field-label" htmlFor="fr-start">
              Window start
            </label>
            <input
              id="fr-start"
              type="time"
              className="input"
              value={windowStart}
              onChange={(e) => setWindowStart(e.target.value)}
            />
          </div>

          <div className="field">
            <label className="field-label" htmlFor="fr-end">
              Window end
            </label>
            <input
              id="fr-end"
              type="time"
              className="input"
              value={windowEnd}
              onChange={(e) => setWindowEnd(e.target.value)}
            />
          </div>
        </div>

        <div className="field">
          <span className="field-label">Active days</span>
          <div className="chip-group">
            {DAYS_OF_WEEK.map((d) => (
              <button
                key={d.id}
                type="button"
                className={`chip ${daysOfWeek.includes(d.id) ? 'active' : ''}`}
                onClick={() => toggleDay(d.id)}
              >
                {d.short}
              </button>
            ))}
          </div>
        </div>

        {error && (
          <p className="text-sm fw-600" style={{ color: 'var(--danger)' }}>
            {error}
          </p>
        )}
      </form>
    </Modal>
  );
}
