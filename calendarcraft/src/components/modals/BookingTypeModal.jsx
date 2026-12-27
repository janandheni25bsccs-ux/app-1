import { useEffect, useState } from 'react';
import { Trash2 } from 'lucide-react';
import { useCalendar } from '../../context/CalendarContext.jsx';
import { CALENDAR_COLORS, DURATION_OPTIONS } from '../../models/constants.js';
import { Button } from '../common/Button.jsx';
import { Modal } from '../common/Modal.jsx';

export function BookingTypeModal({ open, bookingType, onClose }) {
  const { addBookingType, updateBookingType, deleteBookingType } = useCalendar();
  const isEditing = Boolean(bookingType?.id);

  const [name, setName] = useState('');
  const [description, setDescription] = useState('');
  const [durationMinutes, setDurationMinutes] = useState(30);
  const [color, setColor] = useState('#3B5BDB');
  const [error, setError] = useState('');

  useEffect(() => {
    if (!open) return;
    setError('');
    if (bookingType?.id) {
      setName(bookingType.name);
      setDescription(bookingType.description || '');
      setDurationMinutes(bookingType.durationMinutes);
      setColor(bookingType.color || '#3B5BDB');
    } else {
      setName('');
      setDescription('');
      setDurationMinutes(30);
      setColor('#3B5BDB');
    }
  }, [open, bookingType]);

  const handleSubmit = (e) => {
    e.preventDefault();
    if (!name.trim()) {
      setError('Event type name is required.');
      return;
    }
    const payload = {
      name: name.trim(),
      description: description.trim(),
      durationMinutes: Number(durationMinutes),
      color,
      enabled: bookingType?.enabled ?? true,
    };
    if (isEditing) {
      updateBookingType(bookingType.id, payload);
    } else {
      addBookingType(payload);
    }
    onClose();
  };

  return (
    <Modal
      open={open}
      onClose={onClose}
      title={isEditing ? 'Edit Event Type' : 'New Event Type'}
      subtitle="Define a bookable slot option visitors can pick from your link."
      footerSpread={isEditing}
      footer={
        <>
          {isEditing && (
            <Button
              variant="danger-soft"
              onClick={() => {
                deleteBookingType(bookingType.id);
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
            <Button variant="primary" type="submit" form="bt-form">
              {isEditing ? 'Save Changes' : 'Create Type'}
            </Button>
          </div>
        </>
      }
    >
      <form id="bt-form" className="stack-md" onSubmit={handleSubmit}>
        <div className="field">
          <label className="field-label" htmlFor="bt-name">
            Name
          </label>
          <input
            id="bt-name"
            className="input"
            placeholder="e.g. Architecture Office Hours"
            value={name}
            onChange={(e) => {
              setName(e.target.value);
              if (error) setError('');
            }}
            autoFocus
          />
        </div>

        <div className="field">
          <label className="field-label" htmlFor="bt-desc">
            Description
          </label>
          <textarea
            id="bt-desc"
            className="textarea"
            placeholder="What should visitors expect from this session?"
            value={description}
            onChange={(e) => setDescription(e.target.value)}
          />
        </div>

        <div className="field">
          <label className="field-label" htmlFor="bt-dur">
            Duration
          </label>
          <select
            id="bt-dur"
            className="select"
            value={durationMinutes}
            onChange={(e) => setDurationMinutes(Number(e.target.value))}
          >
            {DURATION_OPTIONS.map((m) => (
              <option key={m} value={m}>
                {m} minutes
              </option>
            ))}
          </select>
        </div>

        <div className="field">
          <span className="field-label">Accent color</span>
          <div className="swatch-row">
            {CALENDAR_COLORS.map((c) => (
              <button
                key={c.value}
                type="button"
                className={`swatch ${color === c.value ? 'selected' : ''}`}
                style={{ backgroundColor: c.value }}
                onClick={() => setColor(c.value)}
                aria-label={`Select ${c.name}`}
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
