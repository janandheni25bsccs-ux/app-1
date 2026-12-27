import { addDays, atMinutes, startOfDay } from '../services/dateUtils.js';
import {
  createBookingType,
  createCalendarEvent,
  createCalendarSource,
  createDefaultPreferences,
  createFocusRule,
} from '../models/factories.js';

/**
 * Generates realistic multi-calendar sample data anchored relative to today,
 * including one intentional overlap so conflict detection shines on first load.
 */
export function buildSeedState() {
  const today = startOfDay(new Date());

  const calendars = [
    createCalendarSource({
      id: 'cal-work',
      name: 'Work',
      category: 'work',
      color: '#3B5BDB',
      isVisible: true,
      isDefault: true,
    }),
    createCalendarSource({
      id: 'cal-personal',
      name: 'Personal',
      category: 'personal',
      color: '#0CA678',
      isVisible: true,
    }),
    createCalendarSource({
      id: 'cal-team',
      name: 'Product Team',
      category: 'team',
      color: '#7048E8',
      isVisible: true,
    }),
    createCalendarSource({
      id: 'cal-family',
      name: 'Family',
      category: 'family',
      color: '#E8590C',
      isVisible: true,
    }),
  ];

  const slot = (dayOffset, startMin, endMin, data) =>
    createCalendarEvent({
      ...data,
      startTime: atMinutes(addDays(today, dayOffset), startMin).toISOString(),
      endTime: atMinutes(addDays(today, dayOffset), endMin).toISOString(),
    });

  const events = [
    // Today (includes an intentional double booking at 11:00–11:30)
    slot(0, 9 * 60 + 30, 10 * 60, {
      id: 'evt-today-1',
      calendarId: 'cal-team',
      title: 'Daily Product Standup',
      location: 'Google Meet',
      description: 'Quick sync on sprint goals, blockers, and release readiness.',
      kind: 'meeting',
    }),
    slot(0, 10 * 60 + 30, 11 * 60 + 30, {
      id: 'evt-today-2',
      calendarId: 'cal-work',
      title: 'Q1 Roadmap Review',
      location: 'Conference Room B',
      description: 'Align on quarterly milestones with leadership stakeholders.',
      kind: 'meeting',
    }),
    slot(0, 11 * 60, 11 * 60 + 45, {
      id: 'evt-today-3',
      calendarId: 'cal-personal',
      title: 'Dentist Checkup Call',
      location: 'Phone',
      description: 'Rescheduling confirmation and follow-up details.',
      kind: 'personal',
    }),
    slot(0, 14 * 60, 15 * 60, {
      id: 'evt-today-4',
      calendarId: 'cal-team',
      title: 'Design System Critique',
      location: 'Figma Huddle',
      description: 'Review updated dark mode tokens and accessible button specs.',
      kind: 'meeting',
    }),
    slot(0, 16 * 60, 16 * 60 + 30, {
      id: 'evt-today-5',
      calendarId: 'cal-work',
      title: '1:1 with Maya Lin',
      location: 'Zoom',
      description: 'Weekly check-in on onboarding and career goals.',
      kind: 'booking',
      guestName: 'Maya Lin',
      guestEmail: 'maya@example.com',
    }),

    // Tomorrow
    slot(1, 9 * 60, 10 * 60 + 30, {
      id: 'evt-tom-1',
      calendarId: 'cal-work',
      title: 'Deep Focus: Architecture Spec',
      location: 'Do Not Disturb',
      description: 'Draft offline sync strategy and caching rules.',
      kind: 'focus',
      ruleId: 'focus-deep-work',
    }),
    slot(1, 11 * 60 + 30, 12 * 60 + 30, {
      id: 'evt-tom-2',
      calendarId: 'cal-team',
      title: 'API Integration Sync',
      location: 'Room 4A',
      description: 'Confirm schema contracts for calendar import webhooks.',
      kind: 'meeting',
    }),
    slot(1, 15 * 60, 16 * 60, {
      id: 'evt-tom-3',
      calendarId: 'cal-family',
      title: 'Soccer Practice Pickup',
      location: 'Westfield Park',
      description: 'Bring water bottles and rain jackets.',
      kind: 'personal',
    }),

    // Day +2
    slot(2, 10 * 60, 11 * 60, {
      id: 'evt-d2-1',
      calendarId: 'cal-work',
      title: 'Customer Discovery Interview',
      location: 'Google Meet',
      description: 'Interview enterprise admin about team scheduling pain points.',
      kind: 'booking',
      guestName: 'Jordan Lee',
      guestEmail: 'jordan@acme.io',
    }),
    slot(2, 13 * 60 + 30, 14 * 60 + 30, {
      id: 'evt-d2-2',
      calendarId: 'cal-team',
      title: 'Sprint Retrospective',
      location: 'Miro Board',
      description: 'Reflect on wins, friction points, and next sprint experiments.',
      kind: 'meeting',
    }),
    slot(2, 17 * 60 + 30, 18 * 60 + 30, {
      id: 'evt-d2-3',
      calendarId: 'cal-personal',
      title: 'Strength Training Session',
      location: 'City Athletics',
      description: 'Upper body session with coach.',
      kind: 'personal',
    }),

    // Day +3
    slot(3, 9 * 60 + 30, 10 * 60 + 30, {
      id: 'evt-d3-1',
      calendarId: 'cal-work',
      title: 'Release Readiness Checklist',
      location: 'Slack Huddle',
      description: 'Verify QA sign-off and rollout schedule.',
      kind: 'meeting',
    }),
    slot(3, 14 * 60, 15 * 60, {
      id: 'evt-d3-2',
      calendarId: 'cal-family',
      title: 'Family Dinner Planning',
      location: 'Home',
      description: 'Grocery list and weekend trip logistics.',
      kind: 'personal',
    }),

    // Yesterday (history context)
    slot(-1, 10 * 60, 11 * 60, {
      id: 'evt-prev-1',
      calendarId: 'cal-work',
      title: 'Monthly KPI Readout',
      location: 'Main Hall',
      description: 'Reviewed retention, conversion, and support metrics.',
      kind: 'meeting',
    }),
    slot(-1, 14 * 60, 15 * 60 + 30, {
      id: 'evt-prev-2',
      calendarId: 'cal-work',
      title: 'Deep Focus: UI Polish',
      location: 'Do Not Disturb',
      description: 'Refined mobile layout and keyboard shortcuts.',
      kind: 'focus',
      ruleId: 'focus-deep-work',
    }),

    // Day +5
    slot(5, 11 * 60, 12 * 60, {
      id: 'evt-d5-1',
      calendarId: 'cal-personal',
      title: 'Coffee with Samira',
      location: 'Harbor Roasters',
      description: 'Catch up on design conferences and book recommendations.',
      kind: 'personal',
    }),
  ];

  const focusRules = [
    createFocusRule({
      id: 'focus-deep-work',
      title: 'Deep Work',
      enabled: true,
      dailyMinutes: 90,
      windowStartMinute: 9 * 60,
      windowEndMinute: 12 * 60 + 30,
      daysOfWeek: [1, 2, 3, 4, 5],
      calendarId: 'cal-work',
    }),
    createFocusRule({
      id: 'focus-planning',
      title: 'Weekly Wrap-Up & Planning',
      enabled: true,
      dailyMinutes: 45,
      windowStartMinute: 15 * 60 + 30,
      windowEndMinute: 17 * 60 + 30,
      daysOfWeek: [4, 5],
      calendarId: 'cal-work',
    }),
  ];

  const bookingTypes = [
    createBookingType({
      id: 'bt-intro-15',
      name: 'Quick Intro Call',
      description: 'A focused 15-minute chat to align on context and next steps.',
      durationMinutes: 15,
      enabled: true,
      color: '#0CA678',
    }),
    createBookingType({
      id: 'bt-sync-30',
      name: 'Product Sync',
      description: 'Standard 30-minute working session for feedback or planning.',
      durationMinutes: 30,
      enabled: true,
      color: '#3B5BDB',
    }),
    createBookingType({
      id: 'bt-deep-60',
      name: 'Design Review Workshop',
      description: 'In-depth 60-minute collaborative review with live Q&A.',
      durationMinutes: 60,
      enabled: true,
      color: '#7048E8',
    }),
  ];

  return {
    calendars,
    events,
    focusRules,
    bookingTypes,
    preferences: createDefaultPreferences(),
  };
}
