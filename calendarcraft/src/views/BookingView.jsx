import { useState } from 'react';
import { Check, Clock, Copy, ExternalLink, Link2, Pencil, Plus } from 'lucide-react';
import { useCalendar } from '../context/CalendarContext.jsx';
import { BOOKING_DOMAIN, DAYS_OF_WEEK } from '../models/constants.js';
import { formatMinuteLabel, slugify } from '../services/dateUtils.js';
import { Badge } from '../components/common/Badge.jsx';
import { Button } from '../components/common/Button.jsx';
import { Card, CardHeader } from '../components/common/Card.jsx';
import { EmptyState } from '../components/common/EmptyState.jsx';

export function BookingView({ onNewType, onEditType, onPreviewType }) {
  const {
    bookingTypes,
    preferences,
    updateBookingType,
    updatePreferences,
    showToast,
  } = useCalendar();

  const [slugDraft, setSlugDraft] = useState(preferences.bookingSlug || 'alex-morgan');
  const [copiedKey, setCopiedKey] = useState(null);

  const baseUrl = `${BOOKING_DOMAIN}/${preferences.bookingSlug || 'alex-morgan'}`;

  const copyText = async (text, key) => {
    try {
      await navigator.clipboard.writeText(text);
    } catch {
      // Fallback for restricted clipboard contexts
      const el = document.createElement('textarea');
      el.value = text;
      document.body.appendChild(el);
      el.select();
      document.execCommand('copy');
      document.body.removeChild(el);
    }
    setCopiedKey(key);
    showToast('Booking link copied to clipboard!', { tone: 'success' });
    window.setTimeout(() => setCopiedKey(null), 1800);
  };

  const handleSaveSlug = (e) => {
    e.preventDefault();
    const cleaned = slugify(slugDraft);
    setSlugDraft(cleaned);
    updatePreferences({ bookingSlug: cleaned });
    showToast('Booking URL updated', { tone: 'success' });
  };

  const workingDayLabels = DAYS_OF_WEEK.filter((d) => preferences.workingDays.includes(d.id))
    .map((d) => d.short)
    .join(', ');

  return (
    <div className="stack-lg">
      {/* Shareable link card */}
      <Card>
        <CardHeader
          title="Your Personal Booking Page"
          subtitle="Share this URL so guests can only pick conflict-free slots inside your working hours."
          action={
            <Badge tone="emerald">
              {formatMinuteLabel(preferences.workStartMinute)} –{' '}
              {formatMinuteLabel(preferences.workEndMinute)}
            </Badge>
          }
        />
        <div className="card-padded stack-md">
          <div className="link-box">
            <Link2 size={16} style={{ color: 'var(--primary)', flexShrink: 0 }} />
            <span className="link-box-url mono">{baseUrl}</span>
            <Button
              variant="primary"
              size="sm"
              onClick={() => copyText(baseUrl, 'main')}
            >
              {copiedKey === 'main' ? <Check size={14} /> : <Copy size={14} />}
              {copiedKey === 'main' ? 'Copied' : 'Copy Link'}
            </Button>
          </div>

          <form
            className="row-wrap"
            style={{ gap: 10, alignItems: 'flex-end' }}
            onSubmit={handleSaveSlug}
          >
            <div className="field" style={{ flex: '1 1 260px' }}>
              <label className="field-label" htmlFor="slug-input">
                Customize booking slug
              </label>
              <input
                id="slug-input"
                className="input mono"
                value={slugDraft}
                onChange={(e) => setSlugDraft(e.target.value)}
                placeholder="your-name"
              />
            </div>
            <Button variant="secondary" type="submit">
              Save Slug
            </Button>
          </form>

          <div className="row-wrap text-xs muted" style={{ gap: 14 }}>
            <span>
              <strong>Active days:</strong> {workingDayLabels || 'None selected'}
            </span>
            <span>
              <strong>Buffer:</strong> {preferences.bufferMinutes} min between meetings
            </span>
            <span>
              <strong>Note:</strong> Offline preview simulates live visitor booking straight into your local calendar.
            </span>
          </div>
        </div>
      </Card>

      {/* Event Types */}
      <Card>
        <CardHeader
          title="Bookable Event Types"
          subtitle="Turn types on/off, customize durations, or test the visitor picker."
          action={
            <Button variant="primary" size="sm" onClick={onNewType}>
              <Plus size={14} /> New Type
            </Button>
          }
        />
        <div className="card-padded">
          {bookingTypes.length === 0 ? (
            <EmptyState
              icon={Link2}
              title="No booking types yet"
              description="Create a 15, 30, or 60 minute session so others can easily book time with you."
              action={
                <Button variant="primary" size="sm" onClick={onNewType}>
                  Create Event Type
                </Button>
              }
            />
          ) : (
            <div className="booking-type-grid">
              {bookingTypes.map((bt) => {
                const url = `${baseUrl}/${slugify(bt.name)}`;
                return (
                  <div
                    key={bt.id}
                    className="booking-type-card"
                    style={{
                      borderTopColor: bt.color,
                      opacity: bt.enabled ? 1 : 0.65,
                    }}
                  >
                    <div className="row-between">
                      <Badge tone="neutral">
                        <Clock size={11} /> {bt.durationMinutes} min
                      </Badge>
                      <div className="row" style={{ gap: 6 }}>
                        <button
                          type="button"
                          role="switch"
                          aria-checked={bt.enabled}
                          aria-label={`Toggle ${bt.name}`}
                          className={`switch ${bt.enabled ? 'on' : ''}`}
                          onClick={() => updateBookingType(bt.id, { enabled: !bt.enabled })}
                        >
                          <span className="switch-thumb" />
                        </button>
                        <Button
                          variant="ghost"
                          size="sm"
                          iconOnly
                          aria-label={`Edit ${bt.name}`}
                          onClick={() => onEditType(bt)}
                        >
                          <Pencil size={13} />
                        </Button>
                      </div>
                    </div>

                    <div>
                      <div className="fw-700" style={{ fontSize: 15.5 }}>
                        {bt.name}
                      </div>
                      <p className="text-xs muted" style={{ marginTop: 4 }}>
                        {bt.description || 'Conflict-free session scheduled automatically.'}
                      </p>
                    </div>

                    <div className="row" style={{ marginTop: 'auto', paddingTop: 6, gap: 8 }}>
                      <Button
                        variant="secondary"
                        size="sm"
                        style={{ flex: 1 }}
                        onClick={() => copyText(url, bt.id)}
                      >
                        {copiedKey === bt.id ? <Check size={13} /> : <Copy size={13} />}
                        {copiedKey === bt.id ? 'Copied' : 'Copy URL'}
                      </Button>
                      <Button
                        variant="soft"
                        size="sm"
                        style={{ flex: 1 }}
                        disabled={!bt.enabled}
                        onClick={() => onPreviewType(bt)}
                      >
                        <ExternalLink size={13} /> Preview
                      </Button>
                    </div>
                  </div>
                );
              })}
            </div>
          )}
        </div>
      </Card>
    </div>
  );
}
