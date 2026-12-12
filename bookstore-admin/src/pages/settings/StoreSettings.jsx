import React, { useState, useEffect, useCallback } from 'react';
import { Save, RefreshCw, CheckCircle2, Store, Truck, Percent, CreditCard } from 'lucide-react';
import settingsApi from '../../api/settingsApi';

const StoreSettings = () => {
  const [settings, setSettings] = useState({
    storeName: '',
    deliveryFee: '',
    taxPercent: '',
    codEnabled: true,
    cardEnabled: true,
  });

  const [loading, setLoading] = useState(true);
  const [syncing, setSyncing] = useState(false);
  const [saving, setSaving] = useState(false);
  const [error, setError] = useState(null);
  const [savedMsg, setSavedMsg] = useState(false);
  const [lastSynced, setLastSynced] = useState(null);

  const fetchSettings = useCallback(async (isBackground = false) => {
    try {
      if (!isBackground) setLoading(true);
      else setSyncing(true);
      setError(null);

      const res = await settingsApi.getSettings();
      const raw = res?.data || res;
      const data = raw?.settings || raw?.data || raw || {};

      setSettings({
        storeName: data.storeName ?? '',
        deliveryFee:
          data.deliveryFee !== undefined && data.deliveryFee !== null
            ? String(data.deliveryFee)
            : '',
        taxPercent:
          data.taxPercent !== undefined && data.taxPercent !== null
            ? String(data.taxPercent)
            : '',
        codEnabled: data.codEnabled ?? true,
        cardEnabled: data.cardEnabled ?? true,
      });

      setLastSynced(new Date());
    } catch (err) {
      console.error('FETCH SETTINGS ERROR:', err);
      if (!isBackground) {
        setError('Store settings load karne mein masla ho gaya.');
      }
    } finally {
      setLoading(false);
      setSyncing(false);
    }
  }, []);

  // Initial load + 15-second real-time auto-sync (jab user save na kar raha ho)
  useEffect(() => {
    fetchSettings(false);

    const interval = setInterval(() => {
      if (!saving) {
        fetchSettings(true);
      }
    }, 15000);

    return () => clearInterval(interval);
  }, [fetchSettings, saving]);

  const handleSave = async (e) => {
    e.preventDefault();
    try {
      setSaving(true);
      setError(null);
      setSavedMsg(false);

      const payload = {
        storeName: settings.storeName.trim(),
        deliveryFee: Number(settings.deliveryFee) || 0,
        taxPercent: Number(settings.taxPercent) || 0,
        codEnabled: Boolean(settings.codEnabled),
        cardEnabled: Boolean(settings.cardEnabled),
      };

      const res = await settingsApi.updateSettings(payload);
      const raw = res?.data || res;
      const updated = raw?.settings || raw?.data || payload;

      setSettings({
        storeName: updated.storeName ?? payload.storeName,
        deliveryFee: String(updated.deliveryFee ?? payload.deliveryFee),
        taxPercent: String(updated.taxPercent ?? payload.taxPercent),
        codEnabled: updated.codEnabled ?? payload.codEnabled,
        cardEnabled: updated.cardEnabled ?? payload.cardEnabled,
      });

      setLastSynced(new Date());
      setSavedMsg(true);
      setTimeout(() => setSavedMsg(false), 3500);
    } catch (err) {
      console.error('SAVE SETTINGS ERROR:', err);
      setError(err?.response?.data?.message || 'Settings save karte waqt error aa gaya.');
    } finally {
      setSaving(false);
    }
  };

  if (loading) {
    return (
      <div className="ocean-card" style={{ textAlign: 'center', padding: '50px', color: 'var(--text-secondary)' }}>
        Loading live store settings...
      </div>
    );
  }

  return (
    <div style={{ width: '100%' }}>
      {/* Responsive Header */}
      <div
        className="page-header"
        style={{
          display: 'flex',
          justifyContent: 'space-between',
          alignItems: 'center',
          flexWrap: 'wrap',
          gap: '12px',
          marginBottom: '20px',
        }}
      >
        <div>
          <h1 className="page-title">Store Settings</h1>
          <p className="page-subtitle">
            Configure delivery charges, tax rates, and payment gateways in real time
            {lastSynced && (
              <span style={{ display: 'block', fontSize: '0.78rem', color: '#22C55E', marginTop: '3px', fontWeight: 600 }}>
                ● Live synced at {lastSynced.toLocaleTimeString()}
              </span>
            )}
          </p>
        </div>

        <button
          type="button"
          onClick={() => fetchSettings(true)}
          disabled={syncing}
          className="btn-ocean-secondary"
          style={{ borderRadius: '9999px', padding: '8px 16px', fontSize: '0.84rem' }}
        >
          <RefreshCw size={15} className={syncing ? 'spin' : ''} />
          {syncing ? 'Syncing...' : 'Sync Live'}
        </button>
      </div>

      {savedMsg && (
        <div
          style={{
            marginBottom: '16px',
            padding: '12px 16px',
            background: '#d1fae5',
            color: '#065f46',
            borderRadius: '10px',
            display: 'flex',
            alignItems: 'center',
            gap: '8px',
            fontWeight: 600,
            fontSize: '0.9rem',
          }}
        >
          <CheckCircle2 size={18} />
          Settings database mein kamiyabi se save ho gayi hain aur mobile app par live update ho gayi hain!
        </div>
      )}

      {error && (
        <div
          style={{
            marginBottom: '16px',
            padding: '12px 16px',
            background: '#fee2e2',
            color: '#b91c1c',
            borderRadius: '10px',
            fontSize: '0.9rem',
          }}
        >
          {error}
        </div>
      )}

      {/* Responsive Grid: Form + Live Checkout Preview Card */}
      <div
        style={{
          display: 'grid',
          gridTemplateColumns: 'repeat(auto-fit, minmax(min(100%, 340px), 1fr))',
          gap: '22px',
          alignItems: 'start',
        }}
      >
        {/* Settings Form */}
        <form onSubmit={handleSave} className="ocean-card" style={{ display: 'flex', flexDirection: 'column', gap: '16px' }}>
          <div>
            <label
              style={{
                display: 'flex',
                alignItems: 'center',
                gap: '6px',
                fontSize: '0.84rem',
                fontWeight: 600,
                marginBottom: '6px',
              }}
            >
              <Store size={15} style={{ color: '#0284C7' }} /> Store Display Name
            </label>
            <input
              className="ocean-input"
              placeholder="e.g., Book Store"
              value={settings.storeName}
              onChange={(e) => setSettings({ ...settings, storeName: e.target.value })}
              required
            />
          </div>

          {/* Responsive 2-column inputs (automatically stack on narrow mobile screens) */}
          <div
            style={{
              display: 'grid',
              gridTemplateColumns: 'repeat(auto-fit, minmax(min(100%, 190px), 1fr))',
              gap: '14px',
            }}
          >
            <div>
              <label
                style={{
                  display: 'flex',
                  alignItems: 'center',
                  gap: '6px',
                  fontSize: '0.84rem',
                  fontWeight: 600,
                  marginBottom: '6px',
                }}
              >
                <Truck size={15} style={{ color: '#0284C7' }} /> Standard Delivery Charge (Rs.)
              </label>
              <input
                type="number"
                min="0"
                step="1"
                className="ocean-input"
                placeholder="e.g., 200"
                value={settings.deliveryFee}
                onChange={(e) => setSettings({ ...settings, deliveryFee: e.target.value })}
                required
              />
            </div>

            <div>
              <label
                style={{
                  display: 'flex',
                  alignItems: 'center',
                  gap: '6px',
                  fontSize: '0.84rem',
                  fontWeight: 600,
                  marginBottom: '6px',
                }}
              >
                <Percent size={15} style={{ color: '#0284C7' }} /> Tax Percentage (%)
              </label>
              <input
                type="number"
                min="0"
                max="100"
                step="0.1"
                className="ocean-input"
                placeholder="e.g., 5"
                value={settings.taxPercent}
                onChange={(e) => setSettings({ ...settings, taxPercent: e.target.value })}
                required
              />
            </div>
          </div>

          {/* Payment Gateways Toggles */}
          <div
            style={{
              display: 'flex',
              flexDirection: 'column',
              gap: '12px',
              padding: '14px',
              borderRadius: '12px',
              background: 'var(--bg-hover, rgba(14, 165, 233, 0.06))',
              border: '1px solid var(--border-color, rgba(148, 163, 184, 0.2))',
            }}
          >
            <span
              style={{
                fontSize: '0.82rem',
                fontWeight: 700,
                color: '#0284C7',
                display: 'flex',
                alignItems: 'center',
                gap: '6px',
              }}
            >
              <CreditCard size={15} /> Active Payment Gateways
            </span>

            <label style={{ display: 'flex', alignItems: 'center', gap: '10px', cursor: 'pointer', fontSize: '0.9rem' }}>
              <input
                type="checkbox"
                checked={settings.codEnabled}
                onChange={(e) => setSettings({ ...settings, codEnabled: e.target.checked })}
                style={{ width: '16px', height: '16px', accentColor: '#0284C7' }}
              />
              Enable Cash on Delivery (COD)
            </label>

            <label style={{ display: 'flex', alignItems: 'center', gap: '10px', cursor: 'pointer', fontSize: '0.9rem' }}>
              <input
                type="checkbox"
                checked={settings.cardEnabled}
                onChange={(e) => setSettings({ ...settings, cardEnabled: e.target.checked })}
                style={{ width: '16px', height: '16px', accentColor: '#0284C7' }}
              />
              Enable Online Card / Stripe Payments
            </label>
          </div>

          <button
            type="submit"
            className="btn-ocean-primary"
            disabled={saving}
            style={{ justifyContent: 'center', width: '100%' }}
          >
            <Save size={16} /> {saving ? 'Saving Configuration...' : 'Save Configuration'}
          </button>
        </form>

        {/* Live App Checkout Preview Card */}
        <div className="ocean-card" style={{ display: 'flex', flexDirection: 'column', gap: '14px' }}>
          <div style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'center' }}>
            <h3 style={{ fontSize: '1.05rem', fontWeight: 700 }}>Live App Checkout Preview</h3>
            <span
              style={{
                fontSize: '0.72rem',
                background: 'rgba(34, 197, 94, 0.15)',
                color: '#16A34A',
                padding: '3px 10px',
                borderRadius: '999px',
                fontWeight: 700,
              }}
            >
              ● Real-Time Preview
            </span>
          </div>

          <p style={{ fontSize: '0.84rem', color: 'var(--text-secondary)' }}>
            Sample calculation for a <strong>Rs. 1,000</strong> book order in <strong>{settings.storeName || 'Book Store'}</strong>:
          </p>

          <div
            style={{
              display: 'flex',
              flexDirection: 'column',
              gap: '10px',
              padding: '14px',
              borderRadius: '12px',
              background: 'var(--bg-hover, rgba(148, 163, 184, 0.08))',
              fontSize: '0.88rem',
            }}
          >
            <div style={{ display: 'flex', justifyContent: 'space-between' }}>
              <span style={{ color: 'var(--text-secondary)' }}>Book Subtotal</span>
              <strong>Rs. 1,000</strong>
            </div>
            <div style={{ display: 'flex', justifyContent: 'space-between' }}>
              <span style={{ color: 'var(--text-secondary)' }}>Delivery Fee</span>
              <strong>Rs. {Number(settings.deliveryFee || 0).toLocaleString()}</strong>
            </div>
            <div style={{ display: 'flex', justifyContent: 'space-between' }}>
              <span style={{ color: 'var(--text-secondary)' }}>Tax ({Number(settings.taxPercent || 0)}%)</span>
              <strong>Rs. {Math.round((1000 * Number(settings.taxPercent || 0)) / 100).toLocaleString()}</strong>
            </div>
            <div
              style={{
                display: 'flex',
                justifyContent: 'space-between',
                paddingTop: '10px',
                borderTop: '1px solid var(--border-color, rgba(148, 163, 184, 0.25))',
                fontSize: '1rem',
              }}
            >
              <strong>Customer Total</strong>
              <strong style={{ color: '#0284C7' }}>
                Rs.{' '}
                {(
                  1000 +
                  Number(settings.deliveryFee || 0) +
                  Math.round((1000 * Number(settings.taxPercent || 0)) / 100)
                ).toLocaleString()}
              </strong>
            </div>
          </div>

          <div style={{ display: 'flex', gap: '8px', flexWrap: 'wrap' }}>
            <span
              style={{
                fontSize: '0.78rem',
                padding: '4px 10px',
                borderRadius: '8px',
                fontWeight: 600,
                background: settings.codEnabled ? 'rgba(34, 197, 94, 0.15)' : 'rgba(239, 68, 68, 0.15)',
                color: settings.codEnabled ? '#16A34A' : '#DC2626',
              }}
            >
              COD: {settings.codEnabled ? 'Active' : 'Disabled'}
            </span>
            <span
              style={{
                fontSize: '0.78rem',
                padding: '4px 10px',
                borderRadius: '8px',
                fontWeight: 600,
                background: settings.cardEnabled ? 'rgba(34, 197, 94, 0.15)' : 'rgba(239, 68, 68, 0.15)',
                color: settings.cardEnabled ? '#16A34A' : '#DC2626',
              }}
            >
              Card / Stripe: {settings.cardEnabled ? 'Active' : 'Disabled'}
            </span>
          </div>
        </div>
      </div>
    </div>
  );
};

export default StoreSettings;