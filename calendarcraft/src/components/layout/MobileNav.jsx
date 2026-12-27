import { CalendarDays, Clock, Link2, Sparkles, Target } from 'lucide-react';
import { useCalendar } from '../../context/CalendarContext.jsx';

const MOBILE_ITEMS = [
  { id: 'today', label: 'Today', icon: Clock },
  { id: 'calendars', label: 'Calendars', icon: CalendarDays },
  { id: 'find-slot', label: 'Find Slot', icon: Sparkles },
  { id: 'focus', label: 'Focus', icon: Target },
  { id: 'booking', label: 'Booking', icon: Link2 },
];

export function MobileNav({ activeView, onSelectView }) {
  const { conflicts } = useCalendar();

  return (
    <nav className="mobile-nav" aria-label="Mobile navigation">
      {MOBILE_ITEMS.map(({ id, label, icon: Icon }) => (
        <button
          key={id}
          type="button"
          className={`mobile-nav-btn ${activeView === id ? 'active' : ''}`}
          onClick={() => onSelectView(id)}
          aria-current={activeView === id ? 'page' : undefined}
        >
          <Icon size={19} />
          <span>{label}</span>
          {id === 'today' && conflicts.length > 0 && <span className="mobile-nav-dot" />}
        </button>
      ))}
    </nav>
  );
}
