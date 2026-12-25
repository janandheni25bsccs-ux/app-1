import { useMemo, useState } from 'react';
import {
  AlertTriangle,
  CalendarPlus,
  Clock,
  ShieldCheck,
  Sparkles,
  Target,
} from 'lucide-react';
import { useCalendar } from '../context/CalendarContext.jsx';
import {
  addDays,
  durationMinutesBetween,
  eventOccursOnDay,
  formatDayName,
  formatDuration,
  formatShortDate,
  formatTime,
  isSameDay,
  isToday,
  startOfDay,
  startOfWeek,
} from '../services/dateUtils.js';
import { computeFreeMinutesForDay, findFreeSlots } from '../services/schedulingEngine.js';
import { EventCard } from '../components/calendar/EventCard.jsx';
import { Badge } from '../components/common/Badge.jsx';
import { Button } from '../components/common/Button.jsx';
import { Card, CardHeader } from '../components/common/Card.jsx';
import { EmptyState } from '../components/common/EmptyState.jsx';
import { KpiTile } from '../components/common/KpiTile.jsx';

export function TodayView({
  onNewEvent,
  onEditEvent,
  onOpenConflicts,
  onNavigate,
}) {
  const {
    visibleEvents,
    events,
    calendarMap,
    preferences,
    conflicts,
    conflictingEventIds,
    defaultCalendarId,
    addEvent,
  } = useCalendar();

  const [selectedDay, setSelectedDay] = useState(() => startOfDay(new Date()));

  const weekDays = useMemo(() => {
    const start = startOfWeek(selectedDay);
    return Array.from({ length: 7 }, (_, i) => addDays(start, i));
  }, [selectedDay]);

  const dayEvents = useMemo(
    () => visibleEvents.filter((e) => eventOccursOnDay(e, selectedDay)),
    [visibleEvents, selectedDay]
  );

  const freeMinutes = useMemo(
    () => computeFreeMinutesForDay(visibleEvents, preferences, selectedDay),
    [visibleEvents, preferences, selectedDay]
  );

  const focusMinutes = useMemo(
    () =>
      dayEvents
        .filter((e) => e.kind === 'focus')
        .reduce((acc, e) => acc + durationMinutesBetween(e.startTime, e.endTime), 0),
    [dayEvents]
  );

  const dayConflicts = useMemo(
    () => conflicts.filter((c) => eventOccursOnDay(c.first, selectedDay)),
    [conflicts, selectedDay]
  );

  const quickSlots = useMemo(
    () =>
      findFreeSlots({
        events,
        preferences,
        durationMinutes: 30,
        startDate: selectedDay,
        daysAhead: 2,
        maxResults: 4,
      }),
    [events, preferences, selectedDay]
  );

  const handleQuickBook = (slot) => {
    addEvent({
      calendarId: defaultCalendarId,
      title: 'Quick Hold',
      description: 'Reserved from Today quick suggestions.',
      startTime: slot.start,
      endTime: slot.end,
      kind: 'meeting',
    });
  };

  return (
    <div className="stack-lg">
      {/* KPI Strip */}
      <div className="kpi-grid">
        <KpiTile
          label={isToday(selectedDay) ? "Today's Events" : 'Scheduled'}
          value={dayEvents.length}
          sublabel={`${dayEvents.filter((e) => e.kind === 'meeting').length} meetings`}
          icon={Clock}
          tone="primary"
        />
        <KpiTile
          label="Free Time"
          value={formatDuration(freeMinutes)}
          sublabel="Inside working hours"
          icon={Sparkles}
          tone="emerald"
          onClick={() => onNavigate('find-slot')}
        />
        <KpiTile
          label="Focus Time"
          value={formatDuration(focusMinutes)}
          sublabel={focusMinutes > 0 ? 'Protected deep work' : 'No blocks today'}
          icon={Target}
          tone="violet"
          onClick={() => onNavigate('focus')}
        />
        <KpiTile
          label="Conflicts"
          value={conflicts.length}
          sublabel={conflicts.length > 0 ? 'Click to resolve overlaps' : 'All calendars synced'}
          icon={conflicts.length > 0 ? AlertTriangle : ShieldCheck}
          tone={conflicts.length > 0 ? 'danger' : 'emerald'}
          onClick={conflicts.length > 0 ? onOpenConflicts : undefined}
        />
      </div>

      {/* Conflict alert banner */}
      {conflicts.length > 0 && (
        <div className="banner banner-danger">
          <div className="row" style={{ gap: 10 }}>
            <AlertTriangle size={20} style={{ color: 'var(--danger)', flexShrink: 0 }} />
            <div>
              <div className="fw-700" style={{ fontSize: 14 }}>
                {conflicts.length} double booking{conflicts.length === 1 ? '' : 's'} detected across your calendars
              </div>
              <div className="text-xs muted">
                {conflicts[0].first.title} overlaps with {conflicts[0].second.title} ({conflicts[0].overlapMinutes} min).
              </div>
            </div>
          </div>
          <Button variant="danger" size="sm" onClick={onOpenConflicts}>
            Resolve Now
          </Button>
        </div>
      )}

      {/* 7-day quick strip */}
      <div className="date-strip" role="tablist" aria-label="Select day">
        {weekDays.map((day) => {
          const dEvents = visibleEvents.filter((e) => eventOccursOnDay(e, day));
          const active = isSameDay(day, selectedDay);
          const today = isToday(day);
          const uniqueColors = [...new Set(dEvents.map((e) => calendarMap[e.calendarId]?.color).filter(Boolean))];
          return (
            <button
              key={day.toISOString()}
              type="button"
              role="tab"
              aria-selected={active}
              className={`date-strip-btn ${active ? 'active' : ''} ${today ? 'today' : ''}`}
              onClick={() => setSelectedDay(day)}
            >
              <span className="date-strip-dow">{formatDayName(day)}</span>
              <span className="date-strip-num">{day.getDate()}</span>
              <div className="date-strip-dots">
                {uniqueColors.slice(0, 3).map((c) => (
                  <span
                    key={c}
                    className="date-strip-dot"
                    style={{ background: active ? '#fff' : c }}
                  />
                ))}
              </div>
            </button>
          );
        })}
      </div>

      {/* Main two-column area */}
      <div className="two-col">
        <Card>
          <CardHeader
            title={`Agenda · ${isToday(selectedDay) ? 'Today' : formatShortDate(selectedDay)}`}
            subtitle={
              dayConflicts.length > 0
                ? `${dayEvents.length} events · ${dayConflicts.length} overlap${dayConflicts.length === 1 ? '' : 's'}`
                : `${dayEvents.length} events · No conflicts`
            }
            action={
              <div className="row" style={{ gap: 6 }}>
                {!isToday(selectedDay) && (
                  <Button
                    variant="ghost"
                    size="sm"
                    onClick={() => setSelectedDay(startOfDay(new Date()))}
                  >
                    Today
                  </Button>
                )}
                <Button variant="soft" size="sm" onClick={() => onNewEvent(selectedDay)}>
                  <CalendarPlus size={14} /> Add Event
                </Button>
              </div>
            }
          />
          <div className="card-padded">
            {dayEvents.length === 0 ? (
              <EmptyState
                icon={Sparkles}
                title="Wide-open day!"
                description="No events scheduled across your enabled calendars. Block some focus time or schedule a meeting."
                action={
                  <Button variant="primary" size="sm" onClick={() => onNewEvent(selectedDay)}>
                    Schedule Event
                  </Button>
                }
              />
            ) : (
              <div className="stack-sm" style={{ gap: 10 }}>
                {dayEvents.map((ev) => (
                  <EventCard
                    key={ev.id}
                    event={ev}
                    calendar={calendarMap[ev.calendarId]}
                    hasConflict={conflictingEventIds.has(ev.id)}
                    onClick={onEditEvent}
                  />
                ))}
              </div>
            )}
          </div>
        </Card>

        {/* Right panel: Quick smart slots */}
        <div className="stack-md">
          <Card>
            <CardHeader
              title="Suggested Free Slots"
              subtitle="Best 30-min conflict-free openings"
              action={
                <Button variant="ghost" size="sm" onClick={() => onNavigate('find-slot')}>
                  More
                </Button>
              }
            />
            <div className="card-padded stack-sm">
              {quickSlots.length === 0 ? (
                <p className="text-sm muted">No open 30-minute slots found in this range.</p>
              ) : (
                quickSlots.map((slot) => (
                  <div
                    key={slot.id}
                    className="row-between"
                    style={{
                      padding: '10px 12px',
                      borderRadius: 'var(--radius-sm)',
                      background: 'var(--bg-subtle)',
                      border: '1px solid var(--border)',
                    }}
                  >
                    <div>
                      <div className="text-sm fw-700">
                        {formatShortDate(slot.start)} · {formatTime(slot.start)}
                      </div>
                      <div className="row-wrap" style={{ gap: 5, marginTop: 3 }}>
                        <Badge tone={slot.score >= 85 ? 'emerald' : 'primary'}>
                          Score {slot.score}
                        </Badge>
                        {slot.reasons[0] && (
                          <span className="text-xs muted">{slot.reasons[0]}</span>
                        )}
                      </div>
                    </div>
                    <Button variant="soft" size="sm" onClick={() => handleQuickBook(slot)}>
                      Hold
                    </Button>
                  </div>
                ))
              )}
            </div>
          </Card>

          <Card padded>
            <div className="stack-sm">
              <div className="row" style={{ gap: 8 }}>
                <Target size={17} style={{ color: 'var(--violet)' }} />
                <span className="fw-700">Quick Actions</span>
              </div>
              <Button variant="secondary" onClick={() => onNavigate('find-slot')}>
                <Sparkles size={15} /> Find Ideal Meeting Time
              </Button>
              <Button variant="secondary" onClick={() => onNavigate('focus')}>
                <Target size={15} /> Auto-Block Focus Time
              </Button>
              <Button variant="secondary" onClick={() => onNavigate('booking')}>
                <Clock size={15} /> Share Booking Link
              </Button>
            </div>
          </Card>
        </div>
      </div>
    </div>
  );
}
