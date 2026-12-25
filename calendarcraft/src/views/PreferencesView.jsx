import { useRef } from 'react';
import { Download, RotateCcw, Upload } from 'lucide-react';
import { useCalendar } from '../context/CalendarContext.jsx';
import {
  BUFFER_OPTIONS,
  DAYS_OF_WEEK,
  PERIOD_OPTIONS,
  THEME_OPTIONS,
} from '../models/constants.js';
import { minutesToTimeString, timeStringToMinutes } from '../services/dateUtils.js';
import { Button } from '../components/common/Button.jsx';
import { Card, CardHeader } from '../components/common/Card.jsx';

export function PreferencesView() {
  const {
    preferences,
    updatePreferences,
    exportStateJson,
    importStateJson,
    resetDemoData,
    showToast,
  } = useCalendar();

  const fileInputRef = useRef(null);

  const toggleWorkingDay = (dayId) => {
    const exists = preferences.workingDays.includes(dayId);
    if (exists && preferences.workingDays.length === 1) return; // keep at least 1 day
    const next = exists
      ? preferences.workingDays.filter((d) => d !== dayId)
      : [...preferences.workingDays, dayId].sort();
    updatePreferences({ workingDays: next });
  };

  const handleExport = () => {
    const blob = new Blob([exportStateJson()], { type: 'application/json' });
    const url = URL.createObjectURL(blob);
    const a = document.createElement('a');
    a.href = url;
    a.download = `calendarcraft-backup-${new Date().toISOString().slice(0, 10)}.json`;
    a.click();
    URL.revokeObjectURL(url);
    showToast('Backup exported as JSON', { tone: 'success' });
  };

  const handleImportFile = (e) => {
    const file = e.target.files?.[0];
    if (!file) return;
    const reader = new FileReader();
    reader.onload = () => importStateJson(String(reader.result || ''));
    reader.readAsText(file);
    e.target.value = '';
  };

  const handleReset = () => {
    if (window.confirm('Reset CalendarCraft to the default sample calendars and events?')) {
      resetDemoData();
    }
  };

  return (
    <div className="stack-lg" style={{ maxWidth: 860 }}>
      {/* Appearance & Profile */}
      <Card>
        <CardHeader
          title="Profile & Appearance"
          subtitle="Customize how your name appears on booking pages and pick your theme."
        />
        <div className="card-padded stack-md">
          <div className="form-grid">
            <div className="field">
              <label className="field-label" htmlFor="pref-name">
                Display name
              </label>
              <input
                id="pref-name"
                className="input"
                value={preferences.displayName}
                onChange={(e) => updatePreferences({ displayName: e.target.value })}
              />
            </div>

            <div className="field">
              <span className="field-label">Theme mode</span>
              <div className="segmented" style={{ width: 'fit-content' }}>
                {THEME_OPTIONS.map((t) => (
                  <button
                    key={t.id}
                    type="button"
                    className={`segmented-btn ${preferences.themeMode === t.id ? 'active' : ''}`}
                    onClick={() => updatePreferences({ themeMode: t.id })}
                  >
                    {t.label}
                  </button>
                ))}
              </div>
            </div>

            <div className="field field-full">
              <label className="field-label" htmlFor="pref-bio">
                Booking page bio
              </label>
              <textarea
                id="pref-bio"
                className="textarea"
                value={preferences.bio}
                onChange={(e) => updatePreferences({ bio: e.target.value })}
              />
            </div>
          </div>
        </div>
      </Card>

      {/* Scheduling rules */}
      <Card>
        <CardHeader
          title="Scheduling Rules"
          subtitle="Powers free-slot scoring, conflict warnings, and booking availability."
        />
        <div className="card-padded stack-md">
          <div className="form-grid">
            <div className="field">
              <label className="field-label" htmlFor="pref-start">
                Working day starts
              </label>
              <input
                id="pref-start"
                type="time"
                className="input"
                value={minutesToTimeString(preferences.workStartMinute)}
                onChange={(e) => {
                  const val = timeStringToMinutes(e.target.value);
                  if (val < preferences.workEndMinute - 60) {
                    updatePreferences({ workStartMinute: val });
                  }
                }}
              />
            </div>
            <div className="field">
              <label className="field-label" htmlFor="pref-end">
                Working day ends
              </label>
              <input
                id="pref-end"
                type="time"
                className="input"
                value={minutesToTimeString(preferences.workEndMinute)}
                onChange={(e) => {
                  const val = timeStringToMinutes(e.target.value);
                  if (val > preferences.workStartMinute + 60) {
                    updatePreferences({ workEndMinute: val });
                  }
                }}
              />
            </div>
          </div>

          <div className="field">
            <span className="field-label">Working days</span>
            <div className="chip-group">
              {DAYS_OF_WEEK.map((d) => (
                <button
                  key={d.id}
                  type="button"
                  className={`chip ${preferences.workingDays.includes(d.id) ? 'active' : ''}`}
                  onClick={() => toggleWorkingDay(d.id)}
                >
                  {d.short}
                </button>
              ))}
            </div>
          </div>

          <div className="form-grid">
            <div className="field">
              <span className="field-label">Default meeting period preference</span>
              <div className="segmented" style={{ width: 'fit-content' }}>
                {PERIOD_OPTIONS.map((p) => (
                  <button
                    key={p.id}
                    type="button"
                    className={`segmented-btn ${preferences.preferredPeriod === p.id ? 'active' : ''}`}
                    onClick={() => updatePreferences({ preferredPeriod: p.id })}
                  >
                    {p.label}
                  </button>
                ))}
              </div>
            </div>

            <div className="field">
              <label className="field-label" htmlFor="pref-buffer">
                Buffer between meetings
              </label>
              <select
                id="pref-buffer"
                className="select"
                value={preferences.bufferMinutes}
                onChange={(e) => updatePreferences({ bufferMinutes: Number(e.target.value) })}
              >
                {BUFFER_OPTIONS.map((m) => (
                  <option key={m} value={m}>
                    {m === 0 ? 'No buffer' : `${m} minutes`}
                  </option>
                ))}
              </select>
            </div>
          </div>

          <div
            className="row-between"
            style={{
              padding: '12px 14px',
              borderRadius: 'var(--radius-sm)',
              background: 'var(--bg-subtle)',
              border: '1px solid var(--border)',
            }}
          >
            <div>
              <div className="text-sm fw-600">Avoid back-to-back meetings</div>
              <div className="text-xs muted">
                Enforces at least 5 minutes of breathing room when suggesting free slots.
              </div>
            </div>
            <button
              type="button"
              role="switch"
              aria-checked={preferences.avoidBackToBack}
              aria-label="Avoid back-to-back meetings"
              className={`switch ${preferences.avoidBackToBack ? 'on' : ''}`}
              onClick={() => updatePreferences({ avoidBackToBack: !preferences.avoidBackToBack })}
            >
              <span className="switch-thumb" />
            </button>
          </div>
        </div>
      </Card>

      {/* Offline Data */}
      <Card>
        <CardHeader
          title="Offline Data & Backup"
          subtitle="CalendarCraft saves everything in browser localStorage with zero backend needed."
        />
        <div className="card-padded row-wrap" style={{ gap: 10 }}>
          <Button variant="secondary" onClick={handleExport}>
            <Download size={15} /> Export JSON
          </Button>
          <Button variant="secondary" onClick={() => fileInputRef.current?.click()}>
            <Upload size={15} /> Import JSON
          </Button>
          <input
            ref={fileInputRef}
            type="file"
            accept="application/json"
            style={{ display: 'none' }}
            onChange={handleImportFile}
          />
          <Button variant="danger-soft" onClick={handleReset} style={{ marginLeft: 'auto' }}>
            <RotateCcw size={15} /> Reset Demo Data
          </Button>
        </div>
      </Card>
    </div>
  );
}
