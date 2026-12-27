import { useMemo, useState } from 'react';
import { Pencil, Plus, ShieldCheck, Sparkles, Target, Trash2 } from 'lucide-react';
import { useCalendar } from '../context/CalendarContext.jsx';
import { DAYS_OF_WEEK } from '../models/constants.js';
import {
  addDays,
  durationMinutesBetween,
  formatDuration,
  formatMinuteLabel,
  formatShortDate,
  formatTime,
  startOfWeek,
} from '../services/dateUtils.js';
import { generateFocusBlocksPreview } from '../services/schedulingEngine.js';
import { Badge } from '../components/common/Badge.jsx';
import { Button } from '../components/common/Button.jsx';
import { Card, CardHeader } from '../components/common/Card.jsx';
import { EmptyState } from '../components/common/EmptyState.jsx';

export function FocusView({ onNewRule, onEditRule }) {
  const {
    events,
    focusRules,
    calendarMap,
    preferences,
    defaultCalendarId,
    updateFocusRule,
    applyAutoFocusBlocks,
    deleteEvent,
  } = useCalendar();

  const [daysAhead, setDaysAhead] = useState(7);

  const previewBlocks = useMemo(
    () =>
      generateFocusBlocksPreview({
        events,
        focusRules,
        preferences,
        daysAhead,
        fallbackCalendarId: defaultCalendarId,
      }),
    [events, focusRules, preferences, daysAhead, defaultCalendarId]
  );

  // Weekly focus stats (Mon–Sun of current week)
  const { protectedThisWeekMin, targetThisWeekMin, upcomingFocusEvents } = useMemo(() => {
    const wkStart = startOfWeek(new Date());
    const wkEnd = addDays(wkStart, 7);
    const focusEvents = events
      .filter((e) => e.kind === 'focus')
      .sort((a, b) => new Date(a.startTime).getTime() - new Date(b.startTime).getTime());

    const thisWeekMin = focusEvents
      .filter((e) => {
        const t = new Date(e.startTime).getTime();
        return t >= wkStart.getTime() && t < wkEnd.getTime();
      })
      .reduce((acc, e) => acc + durationMinutesBetween(e.startTime, e.endTime), 0);

    const targetMin = focusRules
      .filter((r) => r.enabled)
      .reduce((acc, r) => acc + r.dailyMinutes * (r.daysOfWeek?.length || 0), 0);

    const upcoming = focusEvents.filter((e) => new Date(e.endTime).getTime() >= Date.now());

    return {
      protectedThisWeekMin: thisWeekMin,
      targetThisWeekMin: targetMin,
      upcomingFocusEvents: upcoming,
    };
  }, [events, focusRules]);

  const progressPct = targetThisWeekMin
    ? Math.min(100, Math.round((protectedThisWeekMin / targetThisWeekMin) * 100))
    : 0;

  return (
    <div className="stack-lg">
      {/* Weekly progress card */}
      <Card padded>
        <div className="row-between" style={{ flexWrap: 'wrap', gap: 14, marginBottom: 14 }}>
          <div>
            <div className="row" style={{ gap: 8 }}>
              <Target size={19} style={{ color: 'var(--violet)' }} />
              <h2 style={{ fontSize: 17, fontWeight: 700 }}>Weekly Focus Progress</h2>
            </div>
            <p className="text-sm muted" style={{ marginTop: 3 }}>
              {formatDuration(protectedThisWeekMin)} protected this week out of{' '}
              {formatDuration(targetThisWeekMin)} weekly goal ({progressPct}%)
            </p>
          </div>
          <div className="row" style={{ gap: 8 }}>
            <select
              className="select"
              style={{ width: 'auto' }}
              value={daysAhead}
              onChange={(e) => setDaysAhead(Number(e.target.value))}
              aria-label="Auto-block window"
            >
              <option value={3}>Next 3 days</option>
              <option value={7}>Next 7 days</option>
              <option value={14}>Next 14 days</option>
            </select>
            <Button
              variant="primary"
              onClick={() => applyAutoFocusBlocks(daysAhead)}
              disabled={previewBlocks.length === 0}
            >
              <Sparkles size={15} />
              {previewBlocks.length > 0
                ? `Auto-Block ${previewBlocks.length} Slot${previewBlocks.length === 1 ? '' : 's'}`
                : 'All Protected'}
            </Button>
          </div>
        </div>
        <div className="progress-track">
          <div className="progress-fill" style={{ width: `${progressPct}%` }} />
        </div>
      </Card>

      <div className="two-col">
        {/* Rules */}
        <Card>
          <CardHeader
            title="Focus Rules"
            subtitle="Recurring rules that reserve open deep-work time"
            action={
              <Button variant="soft" size="sm" onClick={onNewRule}>
                <Plus size={14} /> New Rule
              </Button>
            }
          />
          <div className="card-padded stack-sm" style={{ gap: 12 }}>
            {focusRules.length === 0 ? (
              <EmptyState
                icon={Target}
                title="No focus rules yet"
                description="Create a rule to automatically block uninterrupted deep work each week."
                action={
                  <Button variant="primary" size="sm" onClick={onNewRule}>
                    Create First Rule
                  </Button>
                }
              />
            ) : (
              focusRules.map((rule) => {
                const dayLabels = DAYS_OF_WEEK.filter((d) => rule.daysOfWeek.includes(d.id))
                  .map((d) => d.short)
                  .join(', ');
                return (
                  <div
                    key={rule.id}
                    style={{
                      padding: 14,
                      borderRadius: 'var(--radius-md)',
                      border: '1px solid var(--border)',
                      background: 'var(--bg-subtle)',
                    }}
                  >
                    <div className="row-between">
                      <div className="row" style={{ gap: 8 }}>
                        <button
                          type="button"
                          role="switch"
                          aria-checked={rule.enabled}
                          aria-label={`Toggle ${rule.title}`}
                          className={`switch ${rule.enabled ? 'on' : ''}`}
                          onClick={() => updateFocusRule(rule.id, { enabled: !rule.enabled })}
                        >
                          <span className="switch-thumb" />
                        </button>
                        <span className="fw-700">{rule.title}</span>
                      </div>
                      <Button
                        variant="ghost"
                        size="sm"
                        iconOnly
                        aria-label={`Edit ${rule.title}`}
                        onClick={() => onEditRule(rule)}
                      >
                        <Pencil size={14} />
                      </Button>
                    </div>
                    <div className="row-wrap" style={{ gap: 6, marginTop: 10 }}>
                      <Badge tone="violet">{formatDuration(rule.dailyMinutes)} / day</Badge>
                      <Badge tone="neutral">
                        {formatMinuteLabel(rule.windowStartMinute)} –{' '}
                        {formatMinuteLabel(rule.windowEndMinute)}
                      </Badge>
                      <Badge tone="neutral">{dayLabels}</Badge>
                    </div>
                  </div>
                );
              })
            )}
          </div>
        </Card>

        {/* Preview + Protected blocks */}
        <div className="stack-md">
          <Card>
            <CardHeader
              title={`Pending Auto-Blocks (${previewBlocks.length})`}
              subtitle="Idempotent preview — no duplicates or collisions"
            />
            <div className="card-padded stack-sm">
              {previewBlocks.length === 0 ? (
                <div className="row text-sm" style={{ color: 'var(--emerald)', gap: 8 }}>
                  <ShieldCheck size={17} />
                  Every enabled rule is already protected for the next {daysAhead} days.
                </div>
              ) : (
                previewBlocks.slice(0, 6).map((b) => (
                  <div
                    key={b.id}
                    className="row-between"
                    style={{
                      padding: '9px 12px',
                      borderRadius: 'var(--radius-sm)',
                      background: 'var(--violet-soft)',
                      border: '1px solid var(--violet-border)',
                    }}
                  >
                    <div>
                      <div className="text-sm fw-700">{b.title}</div>
                      <div className="text-xs muted">
                        {formatShortDate(b.startTime)} · {formatTime(b.startTime)} –{' '}
                        {formatTime(b.endTime)}
                      </div>
                    </div>
                    <Badge tone="violet">New</Badge>
                  </div>
                ))
              )}
              {previewBlocks.length > 6 && (
                <span className="text-xs muted">+{previewBlocks.length - 6} more ready to block</span>
              )}
            </div>
          </Card>

          <Card>
            <CardHeader
              title={`Protected Blocks (${upcomingFocusEvents.length})`}
              subtitle="Upcoming focus sessions on your calendar"
            />
            <div className="card-padded stack-sm">
              {upcomingFocusEvents.length === 0 ? (
                <p className="text-sm muted">No upcoming focus blocks yet.</p>
              ) : (
                upcomingFocusEvents.slice(0, 8).map((ev) => (
                  <div
                    key={ev.id}
                    className="row-between"
                    style={{
                      padding: '9px 12px',
                      borderRadius: 'var(--radius-sm)',
                      border: '1px solid var(--border)',
                    }}
                  >
                    <div>
                      <div className="text-sm fw-600">{ev.title}</div>
                      <div className="text-xs muted">
                        {formatShortDate(ev.startTime)} · {formatTime(ev.startTime)} –{' '}
                        {formatTime(ev.endTime)} · {calendarMap[ev.calendarId]?.name || 'Calendar'}
                      </div>
                    </div>
                    <Button
                      variant="ghost"
                      size="sm"
                      iconOnly
                      aria-label={`Remove ${ev.title}`}
                      onClick={() => deleteEvent(ev.id)}
                    >
                      <Trash2 size={14} />
                    </Button>
                  </div>
                ))
              )}
            </div>
          </Card>
        </div>
      </div>
    </div>
  );
}
