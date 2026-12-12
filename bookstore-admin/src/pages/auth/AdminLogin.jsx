import React, { useState } from 'react';
import { useNavigate } from 'react-router-dom';
import { BookOpen, Mail, Lock, Eye, EyeOff, Sun, Moon } from 'lucide-react';
import { useAuth } from '../../context/AuthContext';
import { useTheme } from '../../context/ThemeContext';
import authApi from '../../api/authApi'; // Backend Auth API

const AdminLogin = () => {
  const [email, setEmail] = useState('');
  const [password, setPassword] = useState('');
  const [showPass, setShowPass] = useState(false);
  const [loading, setLoading] = useState(false);
  const [error, setError] = useState(null);

  const { login } = useAuth();
  const { theme, toggleTheme } = useTheme();
  const navigate = useNavigate();

  const handleSubmit = async (e) => {
    e.preventDefault();
    try {
      setLoading(true);
      setError(null);

      // Backend admin-login API ko credentials bhejo
      const res = await authApi.adminLogin({ email, password });
      const data = res.data || res;

      // Auth context mein token aur user data save karo
      if (login) {
        login(data.token || data, data.user);
      } else {
        localStorage.setItem('token', data.token || data);
      }

      navigate('/dashboard');
    } catch (err) {
      setError(err.response?.data?.message || 'Login fail ho gaya. Email ya password ghalat hai.');
    } finally {
      setLoading(false);
    }
  };

  return (
    <div
      style={{
        minHeight: '100vh',
        display: 'flex',
        alignItems: 'center',
        justifyContent: 'center',
        padding: '24px',
        background:
          theme === 'dark'
            ? 'radial-gradient(circle at top right, #0D2B52, #061121 70%)'
            : 'linear-gradient(135deg, #E0F2FE 0%, #F0F8FF 50%, #DBEAFE 100%)',
      }}
    >
      <button
        type="button"
        onClick={toggleTheme}
        className="btn-ocean-secondary"
        style={{ position: 'fixed', top: '20px', right: '24px', borderRadius: '9999px' }}
      >
        {theme === 'dark' ? <Sun size={16} color="#FBBF24" /> : <Moon size={16} color="#0052CC" />}
        {theme === 'dark' ? 'Light Mode' : 'Dark Mode'}
      </button>

      <div
        className="ocean-card"
        style={{
          maxWidth: '900px',
          width: '100%',
          display: 'grid',
          gridTemplateColumns: 'repeat(auto-fit, minmax(320px, 1fr))',
          padding: 0,
          overflow: 'hidden',
        }}
      >
        {/* Left Ocean Hero Banner */}
        <div
          className="ocean-banner-gradient"
          style={{
            borderRadius: 0,
            padding: '44px 36px',
            display: 'flex',
            flexDirection: 'column',
            justifyContent: 'space-between',
          }}
        >
          <div>
            <div
              style={{
                width: '54px',
                height: '54px',
                borderRadius: '14px',
                background: 'rgba(255,255,255,0.2)',
                display: 'flex',
                alignItems: 'center',
                justifyContent: 'center',
                marginBottom: '20px',
              }}
            >
              <BookOpen size={30} color="#FFFFFF" />
            </div>
            <h1 style={{ fontSize: '1.8rem', fontWeight: 700, marginBottom: '8px' }}>
              Book Store Admin
            </h1>
            <p style={{ fontSize: '0.92rem', opacity: 0.9, lineHeight: 1.6 }}>
              Read • Learn • Grow — Manage your bookstore inventory, sale banners, and customer orders seamlessly.
            </p>
          </div>

          <div style={{ marginTop: '36px', fontSize: '0.84rem', opacity: 0.9 }}>
            <p>✓ Real-Time Sales Analytics</p>
            <p>✓ Full Book & Category Control</p>
            <p>✓ Ocean Fresh Dark & Light UI</p>
          </div>
        </div>

        {/* Right Login Form */}
        <form onSubmit={handleSubmit} style={{ padding: '44px 36px', display: 'flex', flexDirection: 'column', justifyContent: 'center' }}>
          <h2 style={{ fontSize: '1.5rem', fontWeight: 700, marginBottom: '6px' }}>Welcome Back!</h2>
          <p style={{ fontSize: '0.86rem', color: 'var(--text-secondary)', marginBottom: '22px' }}>
            Login to your admin account
          </p>

          {error && (
            <div style={{ marginBottom: '16px', padding: '10px 12px', background: '#fee2e2', color: '#b91c1c', borderRadius: '8px', fontSize: '0.85rem' }}>
              {error}
            </div>
          )}

          <div style={{ marginBottom: '16px' }}>
            <label style={{ display: 'block', fontSize: '0.82rem', fontWeight: 500, marginBottom: '6px' }}>
              Email Address
            </label>
            <div style={{ position: 'relative' }}>
              <Mail size={17} style={{ position: 'absolute', left: '14px', top: '50%', transform: 'translateY(-50%)', color: 'var(--text-muted)' }} />
              <input
                type="email"
                className="ocean-input"
                style={{ paddingLeft: '42px' }}
                placeholder="admin@bookstore.com"
                value={email}
                onChange={(e) => setEmail(e.target.value)}
                required
              />
            </div>
          </div>

          <div style={{ marginBottom: '24px' }}>
            <label style={{ display: 'block', fontSize: '0.82rem', fontWeight: 500, marginBottom: '6px' }}>
              Password
            </label>
            <div style={{ position: 'relative' }}>
              <Lock size={17} style={{ position: 'absolute', left: '14px', top: '50%', transform: 'translateY(-50%)', color: 'var(--text-muted)' }} />
              <input
                type={showPass ? 'text' : 'password'}
                className="ocean-input"
                style={{ paddingLeft: '42px', paddingRight: '42px' }}
                placeholder="••••••••"
                value={password}
                onChange={(e) => setPassword(e.target.value)}
                required
              />
              <button
                type="button"
                onClick={() => setShowPass(!showPass)}
                style={{
                  position: 'absolute',
                  right: '12px',
                  top: '50%',
                  transform: 'translateY(-50%)',
                  background: 'none',
                  border: 'none',
                  color: 'var(--text-muted)',
                  cursor: 'pointer',
                }}
              >
                {showPass ? <EyeOff size={17} /> : <Eye size={17} />}
              </button>
            </div>
          </div>

          <button
            type="submit"
            className="btn-ocean-primary"
            style={{ width: '100%', padding: '12px', fontSize: '0.95rem' }}
            disabled={loading}
          >
            {loading ? 'Logging in...' : 'Login to Admin Panel'}
          </button>
        </form>
      </div>
    </div>
  );
};

export default AdminLogin;