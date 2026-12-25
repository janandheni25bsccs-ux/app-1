export function createId(prefix = 'id') {
  const rand = Math.random().toString(36).slice(2, 8);
  const ts = Date.now().toString(36).slice(-4);
  return `${prefix}-${ts}-${rand}`;
}

export function createCalendarSource(overrides = {}) {
  return {
    id: overrides.id ?? createId('cal'),
    name: overrides.name ?? 'New Calendar',
    category: overrides.category ?? 'work',
    color: overrides.color ?? '#3B5BDB',
    isVisible: overrides.isVisible ?? true,
    isDefault: overrides.isDefault ?? false,
  };
}

export function createCalendarEvent(overrides = {}) {
  return {
    id: overrides.id ?? createId('evt'),
    calendarId: overrides.calendarId ?? '',
    title: overrides.title ?? 'Untitled Event',
    description: overrides.description ?? '',
    location: overrides.location ?? '',
    startTime: overrides.startTime ?? new Date().toISOString(),
    endTime: overrides.endTime ?? new Date(Date.now() + 30 * 60000).toISOString(),
    kind: overrides.kind ?? 'meeting',
    isAllDay: overrides.isAllDay ?? false,
    ruleId: overrides.ruleId ?? null,
    guestName: overrides.guestName ?? '',
    guestEmail: overrides.guestEmail ?? '',
  };
}

export function createFocusRule(overrides = {}) {
  return {
    id: overrides.id ?? createId('focus'),
    title: overrides.title ?? 'Deep Work',
    enabled: overrides.enabled ?? true,
    dailyMinutes: overrides.dailyMinutes ?? 90,
    windowStartMinute: overrides.windowStartMinute ?? 9 * 60,
    windowEndMinute: overrides.windowEndMinute ?? 12 * 60 + 30,
    daysOfWeek: overrides.daysOfWeek ?? [1, 2, 3, 4, 5],
    calendarId: overrides.calendarId ?? '',
  };
}

export function createBookingType(overrides = {}) {
  return {
    id: overrides.id ?? createId('bt'),
    name: overrides.name ?? 'Quick Chat',
    description: overrides.description ?? 'A short catch-up session.',
    durationMinutes: overrides.durationMinutes ?? 30,
    enabled: overrides.enabled ?? true,
    color: overrides.color ?? '#3B5BDB',
  };
}

export function createDefaultPreferences(overrides = {}) {
  return {
    displayName: overrides.displayName ?? 'Alex Morgan',
    bio: overrides.bio ?? 'Product designer & engineering lead. Book a time that works best for you.',
    bookingSlug: overrides.bookingSlug ?? 'alex-morgan',
    workStartMinute: overrides.workStartMinute ?? 9 * 60,
    workEndMinute: overrides.workEndMinute ?? 18 * 60,
    workingDays: overrides.workingDays ?? [1, 2, 3, 4, 5],
    preferredPeriod: overrides.preferredPeriod ?? 'morning',
    bufferMinutes: overrides.bufferMinutes ?? 10,
    avoidBackToBack: overrides.avoidBackToBack ?? true,
    themeMode: overrides.themeMode ?? 'light',
  };
}
