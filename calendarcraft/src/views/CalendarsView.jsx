import { useMemo, useState } from 'react';
import { ChevronLeft, ChevronRight, Plus } from 'lucide-react';
import { useCalendar } from '../context/CalendarContext.jsx';
import {
  addDays,
  eventOccursOnDay,
  formatMonthYear,
  formatShortDate,
  startOfDay,
  startOfWeek,
} from '../services/dateUtils.js';
import { CalendarSourceList } from '../components/calendar/CalendarSourceList.jsx';
import { EventCard } from '../components/calendar/EventCard.jsx';
import { MonthGrid } from '../components/calendar/MonthGrid.jsx';
import { WeekTimeline } from '../components/calendar/WeekTimeline.jsx';
import { Button } from '../components/common/Button.jsx';
import { Card, CardHeader } from '../components/common/Card.jsx';

export function CalendarsView({
  onNewEvent,
  onEditEvent,
  onNewCalendar,
  onEditCalendar,
}) {
  const { visibleEvents, calendarMap, conflictingEventIds } = useCalendar();
  const [mode, setMode] = useState('month'); // 'month' | 'week'
  const [anchorDate, setAnchorDate] = useState(() => startOfDay(new Date()));
  const [selectedDate, setSelectedDate] = useState(() => startOfDay(new Date()));

  const selectedDayEvents = useMemo(
    () => visibleEvents.filter((e) => eventOccursOnDay(e, selectedDate)),
    [visibleEvents, selectedDate]
  );

  const shiftPeriod = (direction) => {
    setAnchorDate((prev) => {
      if (mode === 'week') return addDays(prev, direction * 7);
      const next = new Date(prev);
      next.setMonth(next.getMonth() + direction);
      return next;
    });
  };

  const goToday = () => {
    const t = startOfDay(new Date());
    setAnchorDate(t);
    setSelectedDate(t);
  };

  const periodLabel = useMemo(() => {
    if (mode === 'month') return formatMonthYear(anchorDate);
    const start = startOfWeek(anchorDate);
    const end = addDays(start, 6);
    return `${formatShortDate(start)} – ${formatShortDate(end)}`;
  }, [mode, anchorDate]);

  return (
    <div className="stack-lg">
      {/* Toolbar */}
      <div className="row-between" style={{ flexWrap: 'wrap', gap: 12 }}>
        <div className="row" style={{ gap: 8 }}>
          <Button variant="secondary" size="sm" onClick={goToday}>
            Today
          </Button>
          <Button variant="ghost" size="sm" iconOnly aria-label="Previous period" onClick={() => shiftPeriod(-1)}>
            <ChevronLeft size={17} />
          </Button>
          <Button variant="ghost" size="sm" iconOnly aria-label="Next period" onClick={() => shiftPeriod(1)}>
            <ChevronRight size={17} />
          </Button>
          <h2 style={{ fontSize: 18, fontWeight: 700, marginLeft: 4 }}>{periodLabel}</h2>
        </div>

        <div className="segmented" role="group" aria-label="Calendar layout">
          <button
            type="button"
            className={`segmented-btn ${mode === 'month' ? 'active' : ''}`}
            onClick={() => setMode('month')}
          >
            Month
          </button>
          <button
            type="button"
            className={`segmented-btn ${mode === 'week' ? 'active' : ''}`}
            onClick={() => setMode('week')}
          >
            Week
          </button>
        </div>
      </div>

      {/* Layout */}
      <div className="calendars-layout">
        <div className="stack-md">
          <Card>
            <CardHeader
              title="Calendar Sources"
              subtitle="Toggle visibility or edit"
              action={
                <Button variant="soft" size="sm" onClick={onNewCalendar}>
                  <Plus size={14} /> Add
                </Button>
              }
            />
            <div className="card-padded" style={{ padding: 12 }}>
              <CalendarSourceList onEditCalendar={onEditCalendar} />
            </div>
          </Card>

          <Card>
            <CardHeader
              title={formatShortDate(selectedDate)}
              subtitle={`${selectedDayEvents.length} event${selectedDayEvents.length === 1 ? '' : 's'}`}
              action={
                <Button variant="ghost" size="sm" onClick={() => onNewEvent(selectedDate)}>
                  <Plus size={14} />
                </Button>
              }
            />
            <div className="card-padded stack-sm" style={{ padding: 12 }}>
              {selectedDayEvents.length === 0 ? (
                <p className="text-xs muted" style={{ padding: '6px 4px' }}>
                  No events on this day. Click + to schedule one.
                </p>
              ) : (
                selectedDayEvents.map((ev) => (
                  <EventCard
                    key={ev.id}
                    event={ev}
                    calendar={calendarMap[ev.calendarId]}
                    hasConflict={conflictingEventIds.has(ev.id)}
                    onClick={onEditEvent}
                  />
                ))
              )}
            </div>
          </Card>
        </div>

        <div>
          {mode === 'month' ? (
            <MonthGrid
              monthDate={anchorDate}
              selectedDate={selectedDate}
              events={visibleEvents}
              calendarMap={calendarMap}
              conflictingEventIds={conflictingEventIds}
              onSelectDate={setSelectedDate}
              onEventClick={onEditEvent}
            />
          ) : (
            <WeekTimeline
              anchorDate={anchorDate}
              events={visibleEvents}
              calendarMap={calendarMap}
              conflictingEventIds={conflictingEventIds}
              onSelectSlot={(start) => onNewEvent(start)}
              onEventClick={onEditEvent}
            />
          )}
        </div>
      </div>
    </div>
  );
}
