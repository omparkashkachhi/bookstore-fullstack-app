import React, { useState, useEffect, useCallback } from 'react';
import { useNavigate } from 'react-router-dom';
import { BookPlus, BookOpen, ShoppingCart, Users, DollarSign, Sparkles, RefreshCw } from 'lucide-react';
import StatCard from '../../components/StatCard';
import StatusBadge from '../../components/StatusBadge';
import dashboardApi from '../../api/dashboardApi';
import orderApi from '../../api/orderApi';
import bookApi from '../../api/bookApi'; // Agar available ho to exact books count ke liye

const Dashboard = () => {
  const navigate = useNavigate();

  const [stats, setStats] = useState({
    totalRevenue: 0,
    totalOrders: 0,
    totalBooks: 0,
    totalUsers: 0,
  });

  const [recentOrders, setRecentOrders] = useState([]);
  const [weeklyChart, setWeeklyChart] = useState([
    { day: 'Mon', amount: 0, height: 10 },
    { day: 'Tue', amount: 0, height: 10 },
    { day: 'Wed', amount: 0, height: 10 },
    { day: 'Thu', amount: 0, height: 10 },
    { day: 'Fri', amount: 0, height: 10 },
    { day: 'Sat', amount: 0, height: 10 },
    { day: 'Sun', amount: 0, height: 10 },
  ]);
  const [loading, setLoading] = useState(true);
  const [refreshing, setRefreshing] = useState(false);
  const [lastUpdated, setLastUpdated] = useState(null);
  const [error, setError] = useState(null);

  const quickActions = [
    { label: 'Add Books', icon: <BookPlus size={26} />, path: '/books/new', color: '#0052CC' },
    { label: 'Manage Books', icon: <BookOpen size={26} />, path: '/books', color: '#0EA5E9' },
    { label: 'Manage Orders', icon: <ShoppingCart size={26} />, path: '/orders', color: '#0284C7' },
    { label: 'Users', icon: <Users size={26} />, path: '/users', color: '#2563EB' },
  ];

  // Helper: Orders array extract karne ke liye
  const extractArray = (res, key) => {
    const raw = res?.data || res;
    if (Array.isArray(raw)) return raw;
    if (raw?.[key] && Array.isArray(raw[key])) return raw[key];
    if (raw?.data && Array.isArray(raw.data)) return raw.data;
    if (raw && typeof raw === 'object') {
      const found = Object.values(raw).find((val) => Array.isArray(val));
      return found || [];
    }
    return [];
  };

  // Helper: Last 7 days ka real revenue chart calculate karna
  const buildWeeklyChart = (ordersList) => {
    const days = ['Sun', 'Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat'];
    const today = new Date();
    const last7Days = [];

    for (let i = 6; i >= 0; i--) {
      const d = new Date(today);
      d.setDate(today.getDate() - i);
      last7Days.push({
        dateStr: d.toISOString().split('T')[0],
        day: days[d.getDay()],
        amount: 0,
      });
    }

    ordersList.forEach((order) => {
      if (String(order.status || '').toLowerCase() === 'cancelled') return;
      const created = order.createdAt ? new Date(order.createdAt).toISOString().split('T')[0] : null;
      const amt = Number(order.totalAmount || order.totalPrice || order.amount || 0);
      const match = last7Days.find((item) => item.dateStr === created);
      if (match) match.amount += amt;
    });

    const maxAmount = Math.max(...last7Days.map((d) => d.amount), 1);

    return last7Days.map((d) => ({
      day: d.day,
      amount: d.amount,
      height: d.amount === 0 ? 10 : Math.max(18, Math.round((d.amount / maxAmount) * 100)),
    }));
  };

  const fetchDashboardData = useCallback(async (isBackground = false) => {
    try {
      if (!isBackground) setLoading(true);
      else setRefreshing(true);
      setError(null);

      // Stats, All Orders aur Books parallel fetch karo
      const [statsRes, ordersRes, booksRes] = await Promise.allSettled([
        dashboardApi.getStats(),
        orderApi.getAll(), // Saare orders lao taake exact total revenue & count nikle
        bookApi?.getAll ? bookApi.getAll() : Promise.resolve(null),
      ]);

      const statsData =
        statsRes.status === 'fulfilled'
          ? statsRes.value?.data?.data || statsRes.value?.data || statsRes.value || {}
          : {};

      const allOrders =
        ordersRes.status === 'fulfilled' ? extractArray(ordersRes.value, 'orders') : [];

      const allBooks =
        booksRes.status === 'fulfilled' && booksRes.value
          ? extractArray(booksRes.value, 'books')
          : [];

      // Real-time Revenue Calculation (Cancelled orders ko exclude karke)
      const validOrders = allOrders.filter(
        (o) => String(o.status || '').toLowerCase() !== 'cancelled'
      );
      const calculatedRevenue = validOrders.reduce(
        (sum, o) => sum + Number(o.totalAmount || o.totalPrice || o.amount || 0),
        0
      );

      // Newest orders sab se upar sort karo
      const sortedOrders = [...allOrders].sort(
        (a, b) => new Date(b.createdAt || 0) - new Date(a.createdAt || 0)
      );

      setStats({
        totalRevenue: allOrders.length > 0 ? calculatedRevenue : Number(statsData.totalRevenue ?? 0),
        totalOrders: allOrders.length > 0 ? allOrders.length : Number(statsData.totalOrders ?? 0),
        totalBooks: allBooks.length > 0 ? allBooks.length : Number(statsData.totalBooks ?? 0),
        totalUsers: Number(statsData.totalUsers ?? statsData.usersCount ?? 0),
      });

      setRecentOrders(sortedOrders.slice(0, 5));
      setWeeklyChart(buildWeeklyChart(allOrders));
      setLastUpdated(new Date());
    } catch (err) {
      console.error('DASHBOARD FETCH ERROR:', err);
      setError('Dashboard data load karne mein masla ho gaya. Server check karein.');
    } finally {
      setLoading(false);
      setRefreshing(false);
    }
  }, []);

  // Initial Load + Real-Time Auto Polling (Har 15 seconds baad auto sync)
  useEffect(() => {
    fetchDashboardData(false);

    const interval = setInterval(() => {
      fetchDashboardData(true);
    }, 15000);

    return () => clearInterval(interval);
  }, [fetchDashboardData]);

  return (
    <div style={{ display: 'flex', flexDirection: 'column', gap: '24px', width: '100%' }}>
      {/* Top Ocean Banner */}
      <div
        className="ocean-banner-gradient"
        style={{
          padding: '24px 28px',
          display: 'flex',
          justifyContent: 'space-between',
          alignItems: 'center',
          flexWrap: 'wrap',
          gap: '16px',
        }}
      >
        <div style={{ flex: '1 1 260px' }}>
          <h2 style={{ fontSize: 'clamp(1.25rem, 2.5vw, 1.5rem)', fontWeight: 700, marginBottom: '4px' }}>
            Hello, Om Parkash 👋
          </h2>
          <p style={{ fontSize: '0.9rem', opacity: 0.9 }}>
            Manage your Book Store catalog, active sales, and customer orders in real time.
            {lastUpdated && (
              <span style={{ display: 'block', fontSize: '0.78rem', marginTop: '4px', opacity: 0.85 }}>
                ● Live synced at {lastUpdated.toLocaleTimeString()}
              </span>
            )}
          </p>
        </div>

        <div style={{ display: 'flex', alignItems: 'center', gap: '10px', flexWrap: 'wrap' }}>
          <button
            onClick={() => fetchDashboardData(true)}
            disabled={refreshing}
            style={{
              display: 'inline-flex',
              alignItems: 'center',
              gap: '6px',
              padding: '10px 14px',
              borderRadius: '10px',
              border: '1px solid rgba(255,255,255,0.35)',
              background: 'rgba(255,255,255,0.15)',
              color: '#fff',
              fontWeight: 600,
              fontSize: '0.85rem',
              cursor: 'pointer',
            }}
          >
            <RefreshCw size={15} className={refreshing ? 'spin' : ''} />
            {refreshing ? 'Syncing...' : 'Refresh'}
          </button>

          <button className="btn-ocean-gold" onClick={() => navigate('/banners')}>
            <Sparkles size={16} />
            Manage Sale Banners
          </button>
        </div>
      </div>

      {error && (
        <div style={{ padding: '12px 16px', background: '#fee2e2', color: '#b91c1c', borderRadius: '8px', fontSize: '0.9rem' }}>
          {error}
        </div>
      )}

      {/* Quick Action Cards (Responsive Grid) */}
      <div
        style={{
          display: 'grid',
          gridTemplateColumns: 'repeat(auto-fit, minmax(160px, 1fr))',
          gap: '16px',
        }}
      >
        {quickActions.map((action) => (
          <div
            key={action.label}
            className="ocean-card"
            onClick={() => navigate(action.path)}
            style={{
              cursor: 'pointer',
              display: 'flex',
              flexDirection: 'column',
              alignItems: 'center',
              justifyContent: 'center',
              gap: '12px',
              padding: '22px 16px',
              textAlign: 'center',
            }}
          >
            <div
              style={{
                width: '52px',
                height: '52px',
                borderRadius: '16px',
                backgroundColor: 'var(--bg-hover)',
                color: action.color,
                display: 'flex',
                alignItems: 'center',
                justifyContent: 'center',
              }}
            >
              {action.icon}
            </div>
            <span style={{ fontWeight: 600, fontSize: '0.95rem', color: 'var(--text-primary)' }}>
              {action.label}
            </span>
          </div>
        ))}
      </div>

      {/* Stats Row with 100% Real Database Values & Rs. Currency */}
      <div
        style={{
          display: 'grid',
          gridTemplateColumns: 'repeat(auto-fit, minmax(210px, 1fr))',
          gap: '16px',
        }}
      >
        <StatCard
          title="Sales Overview"
          value={`Rs. ${stats.totalRevenue.toLocaleString()}`}
          growth="Live"
          icon={<DollarSign size={24} />}
        />
        <StatCard
          title="Total Orders"
          value={stats.totalOrders.toLocaleString()}
          growth="Real-Time"
          icon={<ShoppingCart size={24} />}
        />
        <StatCard
          title="Total Books"
          value={stats.totalBooks.toLocaleString()}
          growth="Catalog"
          icon={<BookOpen size={24} />}
        />
        <StatCard
          title="Active Readers"
          value={stats.totalUsers.toLocaleString()}
          growth="Users"
          icon={<Users size={24} />}
        />
      </div>

      {/* Dynamic Weekly Revenue Bar Chart + Responsive Recent Orders Table */}
      <div
        style={{
          display: 'grid',
          gridTemplateColumns: 'repeat(auto-fit, minmax(min(100%, 360px), 1fr))',
          gap: '20px',
        }}
      >
        {/* Dynamic Chart Card */}
        <div className="ocean-card" style={{ display: 'flex', flexDirection: 'column', justifyContent: 'space-between' }}>
          <div>
            <p style={{ fontSize: '0.85rem', color: 'var(--text-secondary)' }}>Last 7 Days Revenue Growth</p>
            <h3 style={{ fontSize: 'clamp(1.4rem, 2.5vw, 1.75rem)', fontWeight: 700, marginTop: '4px' }}>
              Rs. {stats.totalRevenue.toLocaleString()}{' '}
              <span style={{ fontSize: '0.85rem', color: '#22C55E', fontWeight: 600 }}>● Live</span>
            </h3>
          </div>

          <div
            style={{
              display: 'flex',
              alignItems: 'flex-end',
              justifyContent: 'space-between',
              height: '165px',
              gap: '10px',
              marginTop: '24px',
              paddingTop: '16px',
            }}
          >
            {weeklyChart.map((item, idx) => (
              <div
                key={item.day}
                title={`${item.day}: Rs. ${item.amount.toLocaleString()}`}
                style={{
                  flex: 1,
                  display: 'flex',
                  flexDirection: 'column',
                  alignItems: 'center',
                  gap: '6px',
                  height: '100%',
                  justifyContent: 'flex-end',
                }}
              >
                <span style={{ fontSize: '0.68rem', color: 'var(--text-secondary)', fontWeight: 600 }}>
                  {item.amount > 0 ? `Rs.${item.amount}` : ''}
                </span>
                <div
                  style={{
                    width: '100%',
                    maxWidth: '34px',
                    height: `${item.height}%`,
                    borderRadius: '8px 8px 4px 4px',
                    background:
                      idx === 6
                        ? 'linear-gradient(180deg, #38BDF8, #0052CC)'
                        : item.amount > 0
                          ? 'rgba(14, 165, 233, 0.65)'
                          : 'rgba(14, 165, 233, 0.2)',
                    transition: 'height 0.4s ease',
                  }}
                />
                <span style={{ fontSize: '0.75rem', color: 'var(--text-secondary)' }}>{item.day}</span>
              </div>
            ))}
          </div>
        </div>

        {/* Recent Orders Card */}
        <div className="ocean-card" style={{ overflow: 'hidden' }}>
          <div style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'center', marginBottom: '16px', gap: '10px' }}>
            <h3 style={{ fontSize: '1.08rem', fontWeight: 600 }}>Recent Customer Orders</h3>
            <button
              className="btn-ocean-primary"
              onClick={() => navigate('/orders')}
              style={{ padding: '7px 14px', fontSize: '0.8rem', whiteSpace: 'nowrap' }}
            >
              See All
            </button>
          </div>

          <div className="ocean-table-wrapper" style={{ width: '100%', overflowX: 'auto' }}>
            {loading ? (
              <p style={{ textAlign: 'center', padding: '20px', color: 'var(--text-secondary)' }}>
                Loading live orders...
              </p>
            ) : recentOrders.length === 0 ? (
              <p style={{ textAlign: 'center', padding: '20px', color: 'var(--text-secondary)' }}>
                Abhi tak koi order nahi aya.
              </p>
            ) : (
              <table className="ocean-table" style={{ width: '100%', minWidth: '420px' }}>
                <thead>
                  <tr>
                    <th>Order ID</th>
                    <th>Customer</th>
                    <th>Amount</th>
                    <th>Status</th>
                  </tr>
                </thead>
                <tbody>
                  {recentOrders.map((order) => {
                    const orderId = order._id || order.id || '';
                    const amount = Number(order.totalAmount || order.totalPrice || order.amount || 0);
                    return (
                      <tr key={orderId}>
                        <td style={{ fontWeight: 600, color: 'var(--accent-sky)' }}>
                          #{order.orderNumber || String(orderId).slice(-6)}
                        </td>
                        <td>{order.user?.name || order.shippingAddress?.fullName || 'Customer'}</td>
                        <td style={{ fontWeight: 600 }}>Rs. {amount.toLocaleString()}</td>
                        <td>
                          <StatusBadge status={order.status} />
                        </td>
                      </tr>
                    );
                  })}
                </tbody>
              </table>
            )}
          </div>
        </div>
      </div>
    </div>
  );
};

export default Dashboard;