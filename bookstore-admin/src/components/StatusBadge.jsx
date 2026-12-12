import React from 'react';

const StatusBadge = ({ status }) => {
  const normalized = status?.toLowerCase();

  const styles = {
    delivered: {
      backgroundColor: 'var(--status-delivered-bg)',
      color: 'var(--status-delivered-text)',
    },
    active: {
      backgroundColor: 'var(--status-delivered-bg)',
      color: 'var(--status-delivered-text)',
    },
    'in stock': {
      backgroundColor: 'var(--status-delivered-bg)',
      color: 'var(--status-delivered-text)',
    },
    processing: {
      backgroundColor: 'var(--status-pending-bg)',
      color: 'var(--status-pending-text)',
    },
    pending: {
      backgroundColor: 'var(--status-pending-bg)',
      color: 'var(--status-pending-text)',
    },
    'low stock': {
      backgroundColor: 'var(--status-pending-bg)',
      color: 'var(--status-pending-text)',
    },
    shipped: {
      backgroundColor: 'var(--status-shipped-bg)',
      color: 'var(--status-shipped-text)',
    },
    cancelled: {
      backgroundColor: 'var(--status-cancelled-bg)',
      color: 'var(--status-cancelled-text)',
    },
    blocked: {
      backgroundColor: 'var(--status-cancelled-bg)',
      color: 'var(--status-cancelled-text)',
    },
  };

  const currentStyle = styles[normalized] || styles.pending;

  return (
    <span
      style={{
        ...currentStyle,
        padding: '4px 12px',
        borderRadius: '9999px',
        fontSize: '0.75rem',
        fontWeight: 600,
        display: 'inline-block',
        textTransform: 'capitalize',
      }}
    >
      {status}
    </span>
  );
};

export default StatusBadge;
