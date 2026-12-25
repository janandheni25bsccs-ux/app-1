export const STORAGE_KEY = 'calendarcraft_state_v1';

export const CALENDAR_CATEGORIES = [
  { id: 'work', label: 'Work' },
  { id: 'personal', label: 'Personal' },
  { id: 'team', label: 'Team' },
  { id: 'family', label: 'Family' },
];

export const CALENDAR_COLORS = [
  { name: 'Indigo', value: '#3B5BDB' },
  { name: 'Emerald', value: '#0CA678' },
  { name: 'Violet', value: '#7048E8' },
  { name: 'Coral', value: '#E8590C' },
  { name: 'Cyan', value: '#1098AD' },
  { name: 'Rose', value: '#D6336C' },
  { name: 'Amber', value: '#E67700' },
  { name: 'Slate', value: '#495057' },
];

export const EVENT_KINDS = [
  { id: 'meeting', label: 'Meeting' },
  { id: 'personal', label: 'Personal' },
  { id: 'focus', label: 'Focus Time' },
  { id: 'booking', label: 'Booking' },
];

export const DAYS_OF_WEEK = [
  { id: 1, short: 'Mon', label: 'Monday' },
  { id: 2, short: 'Tue', label: 'Tuesday' },
  { id: 3, short: 'Wed', label: 'Wednesday' },
  { id: 4, short: 'Thu', label: 'Thursday' },
  { id: 5, short: 'Fri', label: 'Friday' },
  { id: 6, short: 'Sat', label: 'Saturday' },
  { id: 7, short: 'Sun', label: 'Sunday' },
];

export const DURATION_OPTIONS = [15, 30, 45, 60, 90, 120];

export const BUFFER_OPTIONS = [0, 5, 10, 15, 20, 30];

export const PERIOD_OPTIONS = [
  { id: 'morning', label: 'Morning', hint: 'Before 12:30 PM' },
  { id: 'afternoon', label: 'Afternoon', hint: '12:30 PM – 6:00 PM' },
  { id: 'flexible', label: 'Flexible', hint: 'Any working hour' },
];

export const THEME_OPTIONS = [
  { id: 'light', label: 'Light' },
  { id: 'dark', label: 'Dark' },
  { id: 'system', label: 'System' },
];

export const NAV_ITEMS = [
  { id: 'today', label: 'Today' },
  { id: 'calendars', label: 'Calendars' },
  { id: 'find-slot', label: 'Find Slot' },
  { id: 'focus', label: 'Focus' },
  { id: 'booking', label: 'Booking' },
  { id: 'preferences', label: 'Preferences' },
];

export const BOOKING_DOMAIN = 'https://calendarcraft.app/book';
