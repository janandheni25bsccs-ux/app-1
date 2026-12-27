import { useMemo, useState } from 'react';
import { CalendarCheck2, Clock, Sparkles } from 'lucide-react';
import { useCalendar } from '../context/CalendarContext.jsx';
import { DURATION_OPTIONS, PERIOD_OPTIONS } from '../models/constants.js';
import { formatDuration, formatShortDate, formatTime, startOfDay } from '../services/dateUtils.js';
import { findFreeSlots } from '../services/schedulingEngine.js';
import { Badge } from '../components/common/Badge.jsx';
import { Button } from '../components/common/Button.jsx';
import { Card, CardHeader } from '../components/common/Card.jsx';
import { EmptyState } from '../components/common/EmptyState.jsx';

export function FindSlotView() {
  const { events, calendars, defaultCalendarId, preferences, addEvent, showToast } = useCalendar();

  const [durationMinutes, setDurationMinutes] = useState(30);
  const [daysAhead, setDaysAhead] = useState(5);
  const [preferredPeriod, setPreferredPeriod] = useState(preferences.preferredPeriod || 'morning');
  const [respectFocusBlocks, setRespectFocusBlocks] = useState(true);
  const [meetingTitle, setMeetingTitle] = useState('');
  const [targetCalendarId, setTargetCalendarId] = useState(defaultCalendarId);

  const slots = useMemo(
    () =>
      findFreeSlots({
        events,
        preferences,
        durationMinutes,
        startDate: startOfDay(new Date()),
        daysAhead,
        preferredPeriod,
        respectFocusBlocks,
        maxResults: 16,
      }),
    [events, preferences, durationMinutes, daysAhead, preferredPeriod, respectFocusBlocks]
  );

  const handleBookSlot = (slot) => {
    const title = meetingTitle.trim() || `Scheduled Meeting (${durationMinutes}m)`;
    addEvent(
      {
        calendarId: targetCalendarId || defaultCalendarId,
        title,
        description: `Booked using Smart Slot Finder (Match score: ${slot.score}/100).`,
        location: 'Google Meet',
        startTime: slot.start,
        endTime: slot.end,
        kind: 'meeting',
      },
      { silent: true }
    );
    showToast(`Booked "${title}" for ${formatShortDate(slot.start)} at ${formatTime(slot.start)}`, {
      tone: 'success',
    });
  };

  return (
    <div className="stack-lg">
      {/* Filter Card */}
      <Card>
        <CardHeader
          title="Find Your Ideal Free Slot"
          subtitle={`Respects working hours and ${preferences.bufferMinutes}m buffer automatically across all calendars.`}
        />
        <div className="card-padded stack-md">
          <div className="form-grid">
            <div className="field">
              <label className="field-label" htmlFor="fs-title">
                Meeting title (optional)
              </label>
              <input
                id="fs-title"
                className="input"
                placeholder="e.g. Quarterly Planning Sync"
                value={meetingTitle}
                onChange={(e) => setMeetingTitle(e.target.value)}
              />
            </div>

            <div className="field">
              <label className="field-label" htmlFor="fs-cal">
                Save to calendar
              </label>
              <select
                id="fs-cal"
                className="select"
                value={targetCalendarId}
                onChange={(e) => setTargetCalendarId(e.target.value)}
              >
                {calendars.map((c) => (
                  <option key={c.id} value={c.id}>
                    {c.name}
                  </option>
                ))}
              </select>
            </div>
          </div>

          <div className="row-wrap" style={{ gap: 20, justifyContent: 'space-between' }}>
            <div className="field">
              <span className="field-label">Duration</span>
              <div className="chip-group">
                {DURATION_OPTIONS.map((m) => (
                  <button
                    key={m}
                    type="button"
                    className={`chip ${durationMinutes === m ? 'active' : ''}`}
                    onClick={() => setDurationMinutes(m)}
                  >
                    {formatDuration(m)}
                  </button>
                ))}
              </div>
            </div>

            <div className="field">
              <span className="field-label">Date range</span>
              <div className="chip-group">
                {[3, 5, 7, 14].map((d) => (
                  <button
                    key={d}
                    type="button"
                    className={`chip ${daysAhead === d ? 'active' : ''}`}
                    onClick={() => setDaysAhead(d)}
                  >
                    Next {d} days
                  </button>
                ))}
              </div>
            </div>
          </div>

          <div className="row-between" style={{ flexWrap: 'wrap', gap: 12 }}>
            <div className="field">
              <span className="field-label">Preferred period</span>
              <div className="segmented">
                {PERIOD_OPTIONS.map((p) => (
                  <button
                    key={p.id}
                    type="button"
                    className={`segmented-btn ${preferredPeriod === p.id ? 'active' : ''}`}
                    onClick={() => setPreferredPeriod(p.id)}
                  >
                    {p.label}
                  </button>
                ))}
              </div>
            </div>

            <label className="row" style={{ cursor: 'pointer', gap: 10 }}>
              <button
                type="button"
                role="switch"
                aria-checked={respectFocusBlocks}
                className={`switch ${respectFocusBlocks ? 'on' : ''}`}
                onClick={() => setRespectFocusBlocks((v) => !v)}
              >
                <span className="switch-thumb" />
              </button>
              <span className="text-sm fw-600">Protect focus blocks</span>
            </label>
          </div>
        </div>
      </Card>

      {/* Ranked Slots */}
      <Card>
        <CardHeader
          title={`Ranked Suggestions (${slots.length})`}
          subtitle="Higher scores mean better fit with your period preference, buffers, and gap spacing."
        />
        <div className="card-padded">
          {slots.length === 0 ? (
            <EmptyState
              icon={Clock}
              title="No matching free slots found"
              description="Try shortening the duration, expanding the date range, or relaxing your preferred window."
            />
          ) : (
            <div className="stack-sm" style={{ gap: 10 }}>
              {slots.map((slot) => {
                const scoreClass =
                  slot.score >= 86 ? 'score-high' : slot.score >= 72 ? 'score-mid' : 'score-low';
                return (
                  <div key={slot.id} className="slot-card">
                    <div className="row" style={{ gap: 14 }}>
                      <div className={`score-ring ${scoreClass}`}>
                        {slot.score}
                        <span>score</span>
                      </div>
                      <div className="stack-sm" style={{ gap: 4 }}>
                        <div className="fw-700" style={{ fontSize: 15 }}>
                          {formatShortDate(slot.start)} · {formatTime(slot.start)} – {formatTime(slot.end)}
                        </div>
                        <div className="row-wrap" style={{ gap: 6 }}>
                          <Badge tone="neutral">
                            <Clock size={11} /> {formatDuration(slot.durationMinutes)}
                          </Badge>
                          {slot.reasons.map((r) => (
                            <Badge key={r} tone={slot.score >= 86 ? 'emerald' : 'primary'}>
                              <Sparkles size={10} /> {r}
                            </Badge>
                          ))}
                        </div>
                      </div>
                    </div>

                    <Button variant="primary" size="sm" onClick={() => handleBookSlot(slot)}>
                      <CalendarCheck2 size={14} /> Book Slot
                    </Button>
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
