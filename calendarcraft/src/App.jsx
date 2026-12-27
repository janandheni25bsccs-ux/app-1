import { useState } from 'react';
import { CalendarProvider } from './context/CalendarContext.jsx';
import { Sidebar } from './components/layout/Sidebar.jsx';
import { TopBar } from './components/layout/TopBar.jsx';
import { MobileNav } from './components/layout/MobileNav.jsx';
import { ToastContainer } from './components/common/ToastContainer.jsx';
import { EventEditorModal } from './components/modals/EventEditorModal.jsx';
import { ConflictResolutionModal } from './components/modals/ConflictResolutionModal.jsx';
import { CalendarSourceModal } from './components/modals/CalendarSourceModal.jsx';
import { FocusRuleModal } from './components/modals/FocusRuleModal.jsx';
import { BookingTypeModal } from './components/modals/BookingTypeModal.jsx';
import { VisitorBookingModal } from './components/modals/VisitorBookingModal.jsx';
import { TodayView } from './views/TodayView.jsx';
import { CalendarsView } from './views/CalendarsView.jsx';
import { FindSlotView } from './views/FindSlotView.jsx';
import { FocusView } from './views/FocusView.jsx';
import { BookingView } from './views/BookingView.jsx';
import { PreferencesView } from './views/PreferencesView.jsx';

function CalendarCraftShell() {
  const [activeView, setActiveView] = useState('today');

  // Modal states
  const [eventModal, setEventModal] = useState({ open: false, event: null, initialStart: null });
  const [conflictOpen, setConflictOpen] = useState(false);
  const [calendarModal, setCalendarModal] = useState({ open: false, calendar: null });
  const [focusModal, setFocusModal] = useState({ open: false, rule: null });
  const [bookingTypeModal, setBookingTypeModal] = useState({ open: false, bookingType: null });
  const [visitorPreviewType, setVisitorPreviewType] = useState(null);

  const openNewEvent = (initialStart = null) => {
    const start =
      initialStart instanceof Date && !Number.isNaN(initialStart.getTime())
        ? initialStart
        : null;
    setEventModal({ open: true, event: null, initialStart: start });
  };

  const openEditEvent = (event) => {
    setEventModal({ open: true, event, initialStart: null });
  };

  return (
    <div className="app-shell">
      <Sidebar
        activeView={activeView}
        onSelectView={setActiveView}
        onNewEvent={() => openNewEvent()}
        onNewCalendar={() => setCalendarModal({ open: true, calendar: null })}
        onEditCalendar={(cal) => setCalendarModal({ open: true, calendar: cal })}
      />

      <div className="app-main">
        <TopBar
          activeView={activeView}
          onNewEvent={() => openNewEvent()}
          onOpenConflicts={() => setConflictOpen(true)}
          onSelectView={setActiveView}
        />

        <main className="app-content">
          {activeView === 'today' && (
            <TodayView
              onNewEvent={openNewEvent}
              onEditEvent={openEditEvent}
              onOpenConflicts={() => setConflictOpen(true)}
              onNavigate={setActiveView}
            />
          )}

          {activeView === 'calendars' && (
            <CalendarsView
              onNewEvent={openNewEvent}
              onEditEvent={openEditEvent}
              onNewCalendar={() => setCalendarModal({ open: true, calendar: null })}
              onEditCalendar={(cal) => setCalendarModal({ open: true, calendar: cal })}
            />
          )}

          {activeView === 'find-slot' && <FindSlotView />}

          {activeView === 'focus' && (
            <FocusView
              onNewRule={() => setFocusModal({ open: true, rule: null })}
              onEditRule={(rule) => setFocusModal({ open: true, rule })}
            />
          )}

          {activeView === 'booking' && (
            <BookingView
              onNewType={() => setBookingTypeModal({ open: true, bookingType: null })}
              onEditType={(bt) => setBookingTypeModal({ open: true, bookingType: bt })}
              onPreviewType={(bt) => setVisitorPreviewType(bt)}
            />
          )}

          {activeView === 'preferences' && <PreferencesView />}
        </main>
      </div>

      <MobileNav activeView={activeView} onSelectView={setActiveView} />

      {/* Modals */}
      <EventEditorModal
        open={eventModal.open}
        event={eventModal.event}
        initialStart={eventModal.initialStart}
        onClose={() => setEventModal({ open: false, event: null, initialStart: null })}
      />

      <ConflictResolutionModal
        open={conflictOpen}
        onClose={() => setConflictOpen(false)}
      />

      <CalendarSourceModal
        open={calendarModal.open}
        calendar={calendarModal.calendar}
        onClose={() => setCalendarModal({ open: false, calendar: null })}
      />

      <FocusRuleModal
        open={focusModal.open}
        rule={focusModal.rule}
        onClose={() => setFocusModal({ open: false, rule: null })}
      />

      <BookingTypeModal
        open={bookingTypeModal.open}
        bookingType={bookingTypeModal.bookingType}
        onClose={() => setBookingTypeModal({ open: false, bookingType: null })}
      />

      <VisitorBookingModal
        open={Boolean(visitorPreviewType)}
        bookingType={visitorPreviewType}
        onClose={() => setVisitorPreviewType(null)}
      />

      <ToastContainer />
    </div>
  );
}

export default function App() {
  return (
    <CalendarProvider>
      <CalendarCraftShell />
    </CalendarProvider>
  );
}
