import { STORAGE_KEY } from '../models/constants.js';
import { buildSeedState } from '../data/seedData.js';

export function loadState() {
  try {
    const raw = window.localStorage.getItem(STORAGE_KEY);
    if (!raw) return buildSeedState();
    const parsed = JSON.parse(raw);
    if (
      !parsed ||
      !Array.isArray(parsed.calendars) ||
      !Array.isArray(parsed.events) ||
      !parsed.preferences
    ) {
      return buildSeedState();
    }
    return {
      calendars: parsed.calendars,
      events: parsed.events,
      focusRules: Array.isArray(parsed.focusRules) ? parsed.focusRules : [],
      bookingTypes: Array.isArray(parsed.bookingTypes) ? parsed.bookingTypes : [],
      preferences: parsed.preferences,
    };
  } catch (err) {
    console.warn('CalendarCraft: failed to load local state, using seed data.', err);
    return buildSeedState();
  }
}

export function saveState(state) {
  try {
    window.localStorage.setItem(STORAGE_KEY, JSON.stringify(state));
  } catch (err) {
    console.warn('CalendarCraft: failed to save state to localStorage.', err);
  }
}

export function clearState() {
  try {
    window.localStorage.removeItem(STORAGE_KEY);
  } catch (err) {
    console.warn('CalendarCraft: failed to clear localStorage.', err);
  }
}
