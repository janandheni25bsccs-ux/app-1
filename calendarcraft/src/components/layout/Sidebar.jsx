import {
  CalendarDays,
  CalendarPlus,
  Clock,
  Link2,
  Plus,
  Settings,
  Sparkles,
  Target,
} from 'lucide-react';
import { useCalendar } from '../../context/CalendarContext.jsx';
import { Button } from '../common/Button.jsx';
import { CalendarSourceList } from '../calendar/CalendarSourceList.jsx';

const NAV_ICONS = {
  today: Clock,
  calendars: CalendarDays,
  'find-slot': Sparkles,
  focus: Target,
  booking: Link2,
  preferences: Settings,
};

export function Sidebar({
  activeView,
  onSelectView,
  onNewEvent,
  onNewCalendar,
  onEditCalendar,
}) {
  const { conflicts, focusRules } = useCalendar();
  const activeRules = focusRules.filter((r) => r.enabled).length;

  const navItems = [
    { id: 'today', label: 'Today', badge: conflicts.length > 0 ? conflicts.length : null, tone: 'danger' },
    { id: 'calendars', label: 'Calendars' },
    { id: 'find-slot', label: 'Find Slot' },
    { id: 'focus', label: 'Focus', badge: activeRules > 0 ? activeRules : null, tone: 'neutral' },
    { id: 'booking', label: 'Booking' },
    { id: 'preferences', label: 'Preferences' },
  ];

  return (
    <aside className="sidebar" aria-label="Primary navigation">
      <div className="brand">
        <div className="brand-mark" aria-hidden="true">
          <CalendarDays size={20} />
        </div>
        <div>
          <div className="brand-title">CalendarCraft</div>
          <div className="brand-sub">Smart Scheduler</div>
        </div>
      </div>

      <Button variant="primary" className="sidebar-cta" onClick={onNewEvent}>
        <CalendarPlus size={16} />
        New Event
      </Button>

      <nav className="sidebar-nav">
        {navItems.map((item) => {
          const Icon = NAV_ICONS[item.id];
          return (
            <button
              key={item.id}
              type="button"
              className={`nav-item ${activeView === item.id ? 'active' : ''}`}
              onClick={() => onSelectView(item.id)}
              aria-current={activeView === item.id ? 'page' : undefined}
            >
              <Icon size={18} />
              <span>{item.label}</span>
              {item.badge !== null && item.badge !== undefined && (
                <span className={`nav-item-badge ${item.tone === 'neutral' ? 'neutral' : ''}`}>
                  {item.badge}
                </span>
              )}
            </button>
          );
        })}
      </nav>

      <div className="sidebar-section">
        <div className="sidebar-section-header">
          <span>My Calendars</span>
          <button
            type="button"
            className="btn btn-ghost btn-sm btn-icon"
            style={{ width: 24, height: 24, padding: 2 }}
            onClick={onNewCalendar}
            aria-label="Add calendar"
            title="Add calendar"
          >
            <Plus size={14} />
          </button>
        </div>
        <CalendarSourceList onEditCalendar={onEditCalendar} compact />
      </div>

      <div className="sidebar-footer">
        <div className="text-xs muted" style={{ padding: '0 8px' }}>
          Offline-first · All data stored locally in your browser.
        </div>
      </div>
    </aside>
  );
}
