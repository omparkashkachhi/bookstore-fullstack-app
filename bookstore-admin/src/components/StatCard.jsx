import React from 'react';

const StatCard = ({ title, value, growth, icon, iconBg }) => {
  return (
    <div className="ocean-card" style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'center' }}>
      <div>
        <p style={{ fontSize: '0.84rem', color: 'var(--text-secondary)', marginBottom: '6px' }}>
          {title}
        </p>
        <h2 style={{ fontSize: '1.6rem', fontWeight: 700, color: 'var(--text-primary)' }}>
          {value}
        </h2>
        {growth && (
          <span style={{ fontSize: '0.78rem', color: '#22C55E', fontWeight: 600 }}>
            ↑ {growth} <span style={{ color: 'var(--text-muted)', fontWeight: 400 }}>vs last month</span>
          </span>
        )}
      </div>
      <div
        style={{
          width: '50px',
          height: '50px',
          borderRadius: '14px',
          background: iconBg || 'linear-gradient(135deg, #0052CC, #0EA5E9)',
          color: '#FFFFFF',
          display: 'flex',
          alignItems: 'center',
          justifyContent: 'center',
          boxShadow: '0 6px 16px rgba(14, 165, 233, 0.25)',
        }}
      >
        {icon}
      </div>
    </div>
  );
};

export default StatCard;
