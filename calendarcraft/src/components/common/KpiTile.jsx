export function KpiTile({ label, value, sublabel, icon: Icon, tone = 'primary', onClick }) {
  const isDanger = tone === 'danger';
  return (
    <div
      className={`kpi-tile ${isDanger ? 'tone-danger' : ''} ${onClick ? 'clickable' : ''}`.trim()}
      onClick={onClick}
      role={onClick ? 'button' : undefined}
      tabIndex={onClick ? 0 : undefined}
      onKeyDown={
        onClick
          ? (e) => {
              if (e.key === 'Enter' || e.key === ' ') {
                e.preventDefault();
                onClick();
              }
            }
          : undefined
      }
    >
      <div>
        <div className="kpi-label">{label}</div>
        <div className="kpi-value">{value}</div>
        {sublabel && <div className="kpi-sub">{sublabel}</div>}
      </div>
      {Icon && (
        <div className={`kpi-icon ${tone}`}>
          <Icon size={19} />
        </div>
      )}
    </div>
  );
}
