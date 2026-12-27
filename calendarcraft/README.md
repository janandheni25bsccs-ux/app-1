# CalendarCraft — Smart Multi-Calendar Web App

A responsive, offline-first scheduling web application built with **HTML, CSS, JavaScript, and React (Vite)**. Merge multiple calendars, catch and resolve double bookings, find ranked conflict-free time slots, auto-block deep work focus sessions, and preview a shareable booking link — all persisted locally in your browser with no backend required.

## Features

- **Unified Today Agenda** — Daily KPI tiles (events, free time, focus minutes, conflicts), 7-day quick strip, conflict alert banner, chronological agenda, and one-click free-slot holds.
- **Calendars (Month & Week)** — Interactive monthly grid and 7-day hourly timeline with overlap splitting, per-calendar visibility toggles, and full calendar source CRUD with curated colors.
- **Live Double-Booking Prevention** — Sweep-line conflict detection across all calendars, real-time warnings inside the Event Editor with suggested conflict-free alternatives, and a side-by-side Conflict Resolution modal with one-tap auto-move or delete.
- **Smart Free-Slot Finder** — Filter by duration, date range, preferred period (Morning / Afternoon / Flexible), and focus protection. Slots are scored (0–99) based on preference fit, buffers, and gap quality, with one-click booking.
- **Automatic Focus Time** — Define recurring focus rules, track weekly focus progress, preview pending blocks, and idempotently auto-block uninterrupted deep work with zero duplicates or collisions.
- **Shareable Booking Link & Visitor Preview** — Customize your booking slug, copy links, manage bookable event types (15/30/60 min), and launch an interactive Visitor Booking Preview that books straight into your local calendar.
- **Preferences, Themes & Backup** — Light / Dark / System themes, working hours & days, buffer minutes, back-to-back avoidance, JSON export/import, and sample data reset.

## Project Structure

```text
calendarcraft/
├── index.html
├── package.json
├── vite.config.js
├── public/
│   └── favicon.svg
└── src/
    ├── main.jsx
    ├── App.jsx
    ├── styles/
    │   ├── variables.css      # Design tokens (light & dark themes)
    │   ├── global.css         # Reset, layout shell, sidebar, topbar, responsive nav
    │   ├── components.css     # Reusable component styles
    │   └── views.css          # View-specific layouts
    ├── models/
    │   ├── constants.js       # Categories, colors, options, defaults
    │   └── factories.js       # Model creators with unique IDs
    ├── data/
    │   └── seedData.js        # Realistic multi-calendar sample dataset
    ├── services/
    │   ├── dateUtils.js       # Pure date/time helpers
    │   ├── storageService.js  # Versioned localStorage wrapper
    │   └── schedulingEngine.js# Conflict sweep, slot scorer, focus generator, booking slots
    ├── context/
    │   └── CalendarContext.jsx# Global state store, theme sync, toast/undo notifications
    ├── components/
    │   ├── common/            # Button, Card, Badge, Modal, EmptyState, KpiTile, ToastContainer
    │   ├── layout/            # Sidebar, TopBar, MobileNav
    │   ├── calendar/          # EventCard, MonthGrid, WeekTimeline, CalendarSourceList
    │   └── modals/            # EventEditor, ConflictResolution, CalendarSource, FocusRule, BookingType, VisitorBooking
    └── views/
        ├── TodayView.jsx
        ├── CalendarsView.jsx
        ├── FindSlotView.jsx
        ├── FocusView.jsx
        ├── BookingView.jsx
        └── PreferencesView.jsx
```

## Getting Started

```bash
cd calendarcraft
npm install
npm run dev
```

Open the local URL printed by Vite (default `http://localhost:5173`).

To create a production build:

```bash
npm run build
npm run preview
```
