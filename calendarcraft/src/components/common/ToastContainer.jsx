import { AlertCircle, CheckCircle2, Info, X } from 'lucide-react';
import { useCalendar } from '../../context/CalendarContext.jsx';

export function ToastContainer() {
  const { toasts, dismissToast } = useCalendar();
  if (!toasts.length) return null;

  return (
    <div className="toast-container" aria-live="polite">
      {toasts.map((toast) => {
        const Icon =
          toast.tone === 'success'
            ? CheckCircle2
            : toast.tone === 'danger'
              ? AlertCircle
              : Info;
        const color =
          toast.tone === 'success'
            ? 'var(--emerald)'
            : toast.tone === 'danger'
              ? 'var(--danger)'
              : 'var(--primary)';

        return (
          <div key={toast.id} className={`toast ${toast.tone}`}>
            <Icon size={17} style={{ color, flexShrink: 0 }} />
            <span style={{ flex: 1 }}>{toast.message}</span>
            {toast.action && (
              <button
                type="button"
                className="btn btn-soft btn-sm"
                onClick={() => {
                  toast.action.onClick();
                  dismissToast(toast.id);
                }}
              >
                {toast.action.label}
              </button>
            )}
            <button
              type="button"
              className="btn btn-ghost btn-sm btn-icon"
              aria-label="Dismiss notification"
              onClick={() => dismissToast(toast.id)}
              style={{ width: 24, height: 24, padding: 2 }}
            >
              <X size={14} />
            </button>
          </div>
        );
      })}
    </div>
  );
}
