import { useEffect, useState } from 'react';
import { Trash2 } from 'lucide-react';
import { useCalendar } from '../../context/CalendarContext.jsx';
import { CALENDAR_CATEGORIES, CALENDAR_COLORS } from '../../models/constants.js';
import { Button } from '../common/Button.jsx';
import { Modal } from '../common/Modal.jsx';

export function CalendarSourceModal({ open, calendar, onClose }) {
  const { calendars, addCalendar, updateCalendar, deleteCalendar } = useCalendar();
  const isEditing = Boolean(calendar?.id);

  const [name, setName] = useState('');
  const [category, setCategory] = useState('work');
  const [color, setColor] = useState(CALENDAR_COLORS[0].value);
  const [error, setError] = useState('');

  useEffect(() => {
    if (!open) return;
    setError('');
    if (calendar?.id) {
      setName(calendar.name || '');
      setCategory(calendar.category || 'work');
      setColor(calendar.color || CALENDAR_COLORS[0].value);
    } else {
      setName('');
      setCategory('work');
      setColor(CALENDAR_COLORS[calendars.length % CALENDAR_COLORS.length].value);
    }
  }, [open, calendar, calendars.length]);

  const handleSubmit = (e) => {
    e.preventDefault();
    if (!name.trim()) {
      setError('Calendar name is required.');
      return;
    }
    if (isEditing) {
      updateCalendar(calendar.id, { name: name.trim(), category, color });
    } else {
      addCalendar({ name: name.trim(), category, color, isVisible: true });
    }
    onClose();
  };

  return (
    <Modal
      open={open}
      onClose={onClose}
      title={isEditing ? 'Edit Calendar' : 'Add Calendar'}
      subtitle="Color-code and organize events across work, personal, team, or family."
      footerSpread={isEditing && calendars.length > 1}
      footer={
        <>
          {isEditing && calendars.length > 1 && (
            <Button
              variant="danger-soft"
              onClick={() => {
                deleteCalendar(calendar.id);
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
            <Button variant="primary" type="submit" form="cal-source-form">
              {isEditing ? 'Save Changes' : 'Create Calendar'}
            </Button>
          </div>
        </>
      }
    >
      <form id="cal-source-form" className="stack-md" onSubmit={handleSubmit}>
        <div className="field">
          <label className="field-label" htmlFor="cal-name">
            Calendar name
          </label>
          <input
            id="cal-name"
            className="input"
            placeholder="e.g. Side Projects"
            value={name}
            onChange={(e) => {
              setName(e.target.value);
              if (error) setError('');
            }}
            autoFocus
          />
        </div>

        <div className="field">
          <label className="field-label" htmlFor="cal-cat">
            Category
          </label>
          <select
            id="cal-cat"
            className="select"
            value={category}
            onChange={(e) => setCategory(e.target.value)}
          >
            {CALENDAR_CATEGORIES.map((c) => (
              <option key={c.id} value={c.id}>
                {c.label}
              </option>
            ))}
          </select>
        </div>

        <div className="field">
          <span className="field-label">Color</span>
          <div className="swatch-row">
            {CALENDAR_COLORS.map((c) => (
              <button
                key={c.value}
                type="button"
                className={`swatch ${color === c.value ? 'selected' : ''}`}
                style={{ backgroundColor: c.value }}
                title={c.name}
                aria-label={`Select ${c.name}`}
                onClick={() => setColor(c.value)}
              />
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
