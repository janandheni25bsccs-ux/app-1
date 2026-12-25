import { createContext, useCallback, useContext, useEffect, useMemo, useState } from 'react';
import { buildSeedState } from '../data/seedData.js';
import {
  createBookingType,
  createCalendarEvent,
  createCalendarSource,
  createFocusRule,
} from '../models/factories.js';
import {
  detectConflicts,
  generateFocusBlocksPreview,
  getConflictingEventIds,
} from '../services/schedulingEngine.js';
import { clearState, loadState, saveState } from '../services/storageService.js';

const CalendarContext = createContext(null);

export function CalendarProvider({ children }) {
  const [state, setState] = useState(() => loadState());
  const [toasts, setToasts] = useState([]);

  // Persist to localStorage whenever state changes
  useEffect(() => {
    saveState(state);
  }, [state]);

  // Resolve and apply Light / Dark / System theme
  useEffect(() => {
    const mode = state.preferences.themeMode;
    const apply = () => {
      const resolved =
        mode === 'system'
          ? window.matchMedia('(prefers-color-scheme: dark)').matches
            ? 'dark'
            : 'light'
          : mode;
      document.documentElement.setAttribute('data-theme', resolved);
    };
    apply();
    if (mode !== 'system') return undefined;
    const mq = window.matchMedia('(prefers-color-scheme: dark)');
    mq.addEventListener('change', apply);
    return () => mq.removeEventListener('change', apply);
  }, [state.preferences.themeMode]);

  const dismissToast = useCallback((id) => {
    setToasts((prev) => prev.filter((t) => t.id !== id));
  }, []);

  const showToast = useCallback((message, { tone = 'info', action = null, duration = 3800 } = {}) => {
    const id = `toast-${Date.now()}-${Math.random().toString(36).slice(2, 6)}`;
    setToasts((prev) => [...prev.slice(-3), { id, message, tone, action }]);
    if (duration > 0) {
      window.setTimeout(() => {
        setToasts((prev) => prev.filter((t) => t.id !== id));
      }, duration);
    }
  }, []);

  // Derived calendar maps & visible events
  const calendarMap = useMemo(() => {
    const map = {};
    for (const cal of state.calendars) map[cal.id] = cal;
    return map;
  }, [state.calendars]);

  const defaultCalendarId = useMemo(() => {
    return state.calendars.find((c) => c.isDefault)?.id || state.calendars[0]?.id || '';
  }, [state.calendars]);

  const visibleEvents = useMemo(() => {
    return state.events
      .filter((e) => calendarMap[e.calendarId]?.isVisible !== false)
      .sort((a, b) => new Date(a.startTime).getTime() - new Date(b.startTime).getTime());
  }, [state.events, calendarMap]);

  const conflicts = useMemo(() => detectConflicts(visibleEvents), [visibleEvents]);
  const conflictingEventIds = useMemo(() => getConflictingEventIds(conflicts), [conflicts]);

  // Calendar source CRUD
  const addCalendar = useCallback(
    (payload) => {
      const cal = createCalendarSource(payload);
      setState((prev) => ({
        ...prev,
        calendars: [...prev.calendars, cal],
      }));
      showToast(`Added calendar "${cal.name}"`, { tone: 'success' });
      return cal;
    },
    [showToast]
  );

  const updateCalendar = useCallback(
    (id, patch) => {
      setState((prev) => ({
        ...prev,
        calendars: prev.calendars.map((c) => (c.id === id ? { ...c, ...patch } : c)),
      }));
      showToast('Calendar updated', { tone: 'success' });
    },
    [showToast]
  );

  const toggleCalendarVisibility = useCallback((id) => {
    setState((prev) => ({
      ...prev,
      calendars: prev.calendars.map((c) => (c.id === id ? { ...c, isVisible: !c.isVisible } : c)),
    }));
  }, []);

  const deleteCalendar = useCallback(
    (id) => {
      setState((prev) => {
        if (prev.calendars.length <= 1) return prev;
        const remaining = prev.calendars.filter((c) => c.id !== id);
        if (!remaining.some((c) => c.isDefault)) {
          remaining[0] = { ...remaining[0], isDefault: true };
        }
        return {
          ...prev,
          calendars: remaining,
          events: prev.events.filter((e) => e.calendarId !== id),
        };
      });
      showToast('Calendar removed', { tone: 'info' });
    },
    [showToast]
  );

  // Event CRUD
  const addEvent = useCallback(
    (payload, { silent = false } = {}) => {
      const ev = createCalendarEvent({
        ...payload,
        calendarId: payload.calendarId || defaultCalendarId,
      });
      setState((prev) => ({
        ...prev,
        events: [...prev.events, ev],
      }));
      if (!silent) showToast(`Scheduled "${ev.title}"`, { tone: 'success' });
      return ev;
    },
    [defaultCalendarId, showToast]
  );

  const updateEvent = useCallback(
    (id, patch, { silent = false } = {}) => {
      setState((prev) => ({
        ...prev,
        events: prev.events.map((e) => (e.id === id ? { ...e, ...patch } : e)),
      }));
      if (!silent) showToast('Event updated', { tone: 'success' });
    },
    [showToast]
  );

  const deleteEvent = useCallback(
    (id) => {
      let removed = null;
      setState((prev) => {
        removed = prev.events.find((e) => e.id === id) || null;
        return {
          ...prev,
          events: prev.events.filter((e) => e.id !== id),
        };
      });
      if (removed) {
        const snapshot = removed;
        showToast(`Deleted "${snapshot.title}"`, {
          tone: 'info',
          duration: 5000,
          action: {
            label: 'Undo',
            onClick: () => {
              setState((prev) => ({ ...prev, events: [...prev.events, snapshot] }));
            },
          },
        });
      }
    },
    [showToast]
  );

  // Focus rules & idempotent auto-blocking
  const addFocusRule = useCallback(
    (payload) => {
      const rule = createFocusRule({
        ...payload,
        calendarId: payload.calendarId || defaultCalendarId,
      });
      setState((prev) => ({
        ...prev,
        focusRules: [...prev.focusRules, rule],
      }));
      showToast(`Created focus rule "${rule.title}"`, { tone: 'success' });
      return rule;
    },
    [defaultCalendarId, showToast]
  );

  const updateFocusRule = useCallback((id, patch) => {
    setState((prev) => ({
      ...prev,
      focusRules: prev.focusRules.map((r) => (r.id === id ? { ...r, ...patch } : r)),
    }));
  }, []);

  const deleteFocusRule = useCallback(
    (id) => {
      setState((prev) => ({
        ...prev,
        focusRules: prev.focusRules.filter((r) => r.id !== id),
      }));
      showToast('Focus rule deleted', { tone: 'info' });
    },
    [showToast]
  );

  const applyAutoFocusBlocks = useCallback(
    (daysAhead = 7) => {
      const blocks = generateFocusBlocksPreview({
        events: state.events,
        focusRules: state.focusRules,
        preferences: state.preferences,
        daysAhead,
        fallbackCalendarId: defaultCalendarId,
      });
      if (blocks.length === 0) {
        showToast('All focus blocks are already protected for this window.', { tone: 'info' });
        return 0;
      }
      setState((prev) => ({
        ...prev,
        events: [...prev.events, ...blocks],
      }));
      showToast(`Protected ${blocks.length} focus block${blocks.length === 1 ? '' : 's'}!`, {
        tone: 'success',
      });
      return blocks.length;
    },
    [state.events, state.focusRules, state.preferences, defaultCalendarId, showToast]
  );

  // Booking types CRUD
  const addBookingType = useCallback(
    (payload) => {
      const bt = createBookingType(payload);
      setState((prev) => ({
        ...prev,
        bookingTypes: [...prev.bookingTypes, bt],
      }));
      showToast(`Added booking type "${bt.name}"`, { tone: 'success' });
      return bt;
    },
    [showToast]
  );

  const updateBookingType = useCallback((id, patch) => {
    setState((prev) => ({
      ...prev,
      bookingTypes: prev.bookingTypes.map((bt) => (bt.id === id ? { ...bt, ...patch } : bt)),
    }));
  }, []);

  const deleteBookingType = useCallback(
    (id) => {
      setState((prev) => ({
        ...prev,
        bookingTypes: prev.bookingTypes.filter((bt) => bt.id !== id),
      }));
      showToast('Booking type deleted', { tone: 'info' });
    },
    [showToast]
  );

  // Preferences
  const updatePreferences = useCallback((patch) => {
    setState((prev) => ({
      ...prev,
      preferences: { ...prev.preferences, ...patch },
    }));
  }, []);

  const cycleThemeMode = useCallback(() => {
    setState((prev) => {
      const current = prev.preferences.themeMode;
      const next = current === 'light' ? 'dark' : 'light';
      return {
        ...prev,
        preferences: { ...prev.preferences, themeMode: next },
      };
    });
  }, []);

  // Import / export / reset
  const exportStateJson = useCallback(() => JSON.stringify(state, null, 2), [state]);

  const importStateJson = useCallback(
    (rawJson) => {
      try {
        const parsed = JSON.parse(rawJson);
        if (!Array.isArray(parsed.calendars) || !Array.isArray(parsed.events) || !parsed.preferences) {
          throw new Error('Invalid CalendarCraft backup format.');
        }
        setState({
          calendars: parsed.calendars,
          events: parsed.events,
          focusRules: Array.isArray(parsed.focusRules) ? parsed.focusRules : [],
          bookingTypes: Array.isArray(parsed.bookingTypes) ? parsed.bookingTypes : [],
          preferences: parsed.preferences,
        });
        showToast('Backup imported successfully', { tone: 'success' });
        return true;
      } catch (err) {
        showToast(err.message || 'Could not import JSON file', { tone: 'danger' });
        return false;
      }
    },
    [showToast]
  );

  const resetDemoData = useCallback(() => {
    clearState();
    setState(buildSeedState());
    showToast('Sample data restored', { tone: 'success' });
  }, [showToast]);

  const value = useMemo(
    () => ({
      calendars: state.calendars,
      events: state.events,
      visibleEvents,
      calendarMap,
      defaultCalendarId,
      focusRules: state.focusRules,
      bookingTypes: state.bookingTypes,
      preferences: state.preferences,
      conflicts,
      conflictingEventIds,
      toasts,
      showToast,
      dismissToast,
      addCalendar,
      updateCalendar,
      toggleCalendarVisibility,
      deleteCalendar,
      addEvent,
      updateEvent,
      deleteEvent,
      addFocusRule,
      updateFocusRule,
      deleteFocusRule,
      applyAutoFocusBlocks,
      addBookingType,
      updateBookingType,
      deleteBookingType,
      updatePreferences,
      cycleThemeMode,
      exportStateJson,
      importStateJson,
      resetDemoData,
    }),
    [
      state,
      visibleEvents,
      calendarMap,
      defaultCalendarId,
      conflicts,
      conflictingEventIds,
      toasts,
      showToast,
      dismissToast,
      addCalendar,
      updateCalendar,
      toggleCalendarVisibility,
      deleteCalendar,
      addEvent,
      updateEvent,
      deleteEvent,
      addFocusRule,
      updateFocusRule,
      deleteFocusRule,
      applyAutoFocusBlocks,
      addBookingType,
      updateBookingType,
      deleteBookingType,
      updatePreferences,
      cycleThemeMode,
      exportStateJson,
      importStateJson,
      resetDemoData,
    ]
  );

  return <CalendarContext.Provider value={value}>{children}</CalendarContext.Provider>;
}

export function useCalendar() {
  const ctx = useContext(CalendarContext);
  if (!ctx) throw new Error('useCalendar must be used inside CalendarProvider');
  return ctx;
}
