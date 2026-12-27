import { AlertTriangle, Moon, Plus, Settings, Sun } from 'lucide-react';
import { useCalendar } from '../../context/CalendarContext.jsx';
import { formatLongDate } from '../../services/dateUtils.js';
import { Button } from '../common/Button.jsx';

const VIEW_META = {
  today: {
    title: 'Today',
    subtitle: () => formatLongDate(new Date()),
  },
  calendars: {
    title: 'Calendars',
    subtitle: () => 'Merged month & week view across all enabled sources',
  },
  'find-slot': {
    title: 'Find Slot',
    subtitle: () => 'Smart conflict-free scheduling ranked by your preferences',
  },
  focus: {
    title: 'Focus Time',
    subtitle: () => 'Protect deep work automatically without double bookings',
  },
  booking: {
    title: 'Booking Link',
    subtitle: () => 'Share available slots and test the visitor experience',
  },
  preferences: {
    title: 'Preferences',
    subtitle: () => 'Working hours, buffers, theme, and offline backup',
  },
};

export function TopBar({ activeView, onNewEvent, onOpenConflicts, onSelectView }) {
  const { conflicts, preferences, cycleThemeMode } = useCalendar();
  const meta = VIEW_META[activeView] || VIEW_META.today;
  const isDark =
    preferences.themeMode === 'dark' ||
    (preferences.themeMode === 'system' &&
      typeof window !== 'undefined' &&
      window.matchMedia('(prefers-color-scheme: dark)').matches);

  return (
    <header className="topbar">
      <div className="topbar-left">
        <h1 className="topbar-title">{meta.title}</h1>
        <p className="topbar-subtitle">{meta.subtitle()}</p>
      </div>

      <div className="topbar-actions">
        {conflicts.length > 0 && (
          <Button variant="danger-soft" size="sm" onClick={onOpenConflicts}>
            <AlertTriangle size={14} />
            <span className="hide-mobile">
              {conflicts.length} Conflict{conflicts.length === 1 ? '' : 's'}
            </span>
            <span className="show-mobile">{conflicts.length}</span>
          </Button>
        )}

        <Button
          variant="ghost"
          iconOnly
          size="sm"
          aria-label="Toggle color theme"
          title={`Switch to ${isDark ? 'light' : 'dark'} theme`}
          onClick={cycleThemeMode}
        >
          {isDark ? <Sun size={17} /> : <Moon size={17} />}
        </Button>

        <Button
          variant="ghost"
          iconOnly
          size="sm"
          className="show-mobile"
          aria-label="Preferences"
          onClick={() => onSelectView('preferences')}
        >
          <Settings size={17} />
        </Button>

        <Button variant="primary" size="sm" onClick={onNewEvent}>
          <Plus size={15} />
          <span className="hide-mobile">Event</span>
        </Button>
      </div>
    </header>
  );
}
