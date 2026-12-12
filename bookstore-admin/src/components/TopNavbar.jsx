import React, { useState, useEffect, useMemo, useRef, useCallback } from 'react';
import { useNavigate } from 'react-router-dom';
import { Search, Sun, Moon, Bell, X, ArrowUpRight, BookOpen, ShoppingCart, Users } from 'lucide-react';
import { useTheme } from '../context/ThemeContext';
import { useAuth } from '../context/AuthContext';
import bookApi from '../api/bookApi';
import orderApi from '../api/orderApi';
import userApi from '../api/userApi';
import './TopNavbar.css';

const TopNavbar = () => {
  const { theme, toggleTheme } = useTheme();
  const { admin } = useAuth();
  const navigate = useNavigate();
  const searchWrapperRef = useRef(null);

  const [searchQuery, setSearchQuery] = useState('');
  const [books, setBooks] = useState([]);
  const [orders, setOrders] = useState([]);
  const [users, setUsers] = useState([]);
  const [showDropdown, setShowDropdown] = useState(false);

  // Safe array extraction helper
  const extractArray = (res, key) => {
    const raw = res?.data || res;
    if (Array.isArray(raw)) return raw;
    if (Array.isArray(raw?.[key])) return raw[key];
    if (Array.isArray(raw?.data)) return raw.data;
    if (raw && typeof raw === 'object') {
      const found = Object.values(raw).find((val) => Array.isArray(val));
      return found || [];
    }
    return [];
  };

  // Real-time data fetcher (Initial + har 15 seconds auto sync)
  const fetchLiveSearchData = useCallback(async () => {
    try {
      const [booksRes, ordersRes, usersRes] = await Promise.allSettled([
        bookApi?.getAll ? bookApi.getAll() : Promise.resolve(null),
        orderApi?.getAll ? orderApi.getAll() : Promise.resolve(null),
        userApi?.getAll ? userApi.getAll() : Promise.resolve(null),
      ]);

      if (booksRes.status === 'fulfilled' && booksRes.value) {
        setBooks(extractArray(booksRes.value, 'books'));
      }
      if (ordersRes.status === 'fulfilled' && ordersRes.value) {
        setOrders(extractArray(ordersRes.value, 'orders'));
      }
      if (usersRes.status === 'fulfilled' && usersRes.value) {
        setUsers(extractArray(usersRes.value, 'users'));
      }
    } catch (err) {
      console.error('NAVBAR LIVE SEARCH FETCH ERROR:', err);
    }
  }, []);

  useEffect(() => {
    fetchLiveSearchData();
    const interval = setInterval(fetchLiveSearchData, 15000);
    return () => clearInterval(interval);
  }, [fetchLiveSearchData]);

  // Bahar click karne par search dropdown close karein
  useEffect(() => {
    const handleClickOutside = (e) => {
      if (searchWrapperRef.current && !searchWrapperRef.current.contains(e.target)) {
        setShowDropdown(false);
      }
    };
    document.addEventListener('mousedown', handleClickOutside);
    return () => document.removeEventListener('mousedown', handleClickOutside);
  }, []);

  // Instant Real-Time Search Filter (Books + Orders + Customers)
  const searchResults = useMemo(() => {
    const q = searchQuery.trim().toLowerCase();
    if (!q) return { books: [], orders: [], users: [], total: 0 };

    const matchedBooks = books
      .filter((b) => {
        const title = String(b.title || b.name || '').toLowerCase();
        const author = String(b.author || '').toLowerCase();
        const category = String(b.category?.name || b.category || b.genre || '').toLowerCase();
        return title.includes(q) || author.includes(q) || category.includes(q);
      })
      .slice(0, 4);

    const matchedOrders = orders
      .filter((o) => {
        const id = String(o.orderNumber || o._id || o.id || '').toLowerCase();
        const customer = String(o.user?.name || o.shippingAddress?.fullName || '').toLowerCase();
        const status = String(o.status || '').toLowerCase();
        return id.includes(q) || customer.includes(q) || status.includes(q);
      })
      .slice(0, 4);

    const matchedUsers = users
      .filter((u) => {
        const name = String(u.name || u.fullName || '').toLowerCase();
        const email = String(u.email || '').toLowerCase();
        const phone = String(u.phone || '').toLowerCase();
        return name.includes(q) || email.includes(q) || phone.includes(q);
      })
      .slice(0, 4);

    return {
      books: matchedBooks,
      orders: matchedOrders,
      users: matchedUsers,
      total: matchedBooks.length + matchedOrders.length + matchedUsers.length,
    };
  }, [searchQuery, books, orders, users]);

  const handleSelectResult = (path) => {
    setShowDropdown(false);
    setSearchQuery('');
    navigate(path);
  };

  return (
    <header
      className="ocean-navbar"
      style={{
        display: 'flex',
        alignItems: 'center',
        justifyContent: 'space-between',
        flexWrap: 'wrap',
        gap: '12px',
        position: 'relative',
      }}
    >
      {/* Real-Time Global Search Box */}
      <div
        ref={searchWrapperRef}
        className="navbar-search"
        style={{
          position: 'relative',
          flex: '1 1 280px',
          maxWidth: '520px',
          minWidth: '200px',
          display: 'flex',
          alignItems: 'center',
        }}
      >
        <Search size={18} className="search-icon" />
        <input
          type="text"
          value={searchQuery}
          onFocus={() => setShowDropdown(true)}
          onChange={(e) => {
            setSearchQuery(e.target.value);
            setShowDropdown(true);
          }}
          placeholder="Search books, orders (#ORD1001), or customers..."
          style={{ width: '100%', paddingRight: searchQuery ? '32px' : '12px' }}
        />

        {searchQuery && (
          <button
            type="button"
            onClick={() => {
              setSearchQuery('');
              setShowDropdown(false);
            }}
            title="Clear search"
            style={{
              position: 'absolute',
              right: '10px',
              border: 'none',
              background: 'rgba(148, 163, 184, 0.22)',
              color: 'var(--text-primary)',
              borderRadius: '50%',
              width: '22px',
              height: '22px',
              display: 'flex',
              alignItems: 'center',
              justifyContent: 'center',
              cursor: 'pointer',
            }}
          >
            <X size={13} />
          </button>
        )}

        {/* Responsive Live Search Results Dropdown */}
        {showDropdown && searchQuery.trim() !== '' && (
          <div
            className="ocean-card"
            style={{
              position: 'absolute',
              top: 'calc(100% + 10px)',
              left: 0,
              right: 0,
              minWidth: 'min(92vw, 420px)',
              zIndex: 999,
              padding: '14px',
              boxShadow: '0 16px 38px rgba(2, 132, 199, 0.22)',
              maxHeight: '420px',
              overflowY: 'auto',
            }}
          >
            {searchResults.total === 0 ? (
              <p style={{ textAlign: 'center', padding: '14px', color: 'var(--text-secondary)', fontSize: '0.88rem' }}>
                "{searchQuery}" ke liye koi book, order, ya customer nahi mila.
              </p>
            ) : (
              <div style={{ display: 'flex', flexDirection: 'column', gap: '12px' }}>
                {/* Matched Books */}
                {searchResults.books.length > 0 && (
                  <div>
                    <p style={{ fontSize: '0.72rem', fontWeight: 700, textTransform: 'uppercase', color: '#0EA5E9', marginBottom: '6px', display: 'flex', alignItems: 'center', gap: '5px' }}>
                      <BookOpen size={13} /> Books ({searchResults.books.length})
                    </p>
                    <div style={{ display: 'flex', flexDirection: 'column', gap: '5px' }}>
                      {searchResults.books.map((book) => {
                        const bId = book._id || book.id;
                        return (
                          <div
                            key={bId}
                            onClick={() => handleSelectResult('/books')}
                            style={{
                              display: 'flex',
                              justifyContent: 'space-between',
                              alignItems: 'center',
                              gap: '10px',
                              padding: '8px 10px',
                              borderRadius: '9px',
                              backgroundColor: 'var(--bg-hover)',
                              cursor: 'pointer',
                            }}
                          >
                            <div style={{ minWidth: 0 }}>
                              <p style={{ fontWeight: 600, fontSize: '0.88rem', whiteSpace: 'nowrap', overflow: 'hidden', textOverflow: 'ellipsis' }}>
                                {book.title}
                              </p>
                              <p style={{ fontSize: '0.75rem', color: 'var(--text-secondary)' }}>
                                {book.author || 'Unknown'} • {book.category?.name || book.category || book.genre || 'General'}
                              </p>
                            </div>
                            <span style={{ fontWeight: 700, fontSize: '0.82rem', color: '#0284C7', whiteSpace: 'nowrap', display: 'inline-flex', alignItems: 'center', gap: '3px' }}>
                              Rs. {Number(book.price || 0).toLocaleString()} <ArrowUpRight size={13} />
                            </span>
                          </div>
                        );
                      })}
                    </div>
                  </div>
                )}

                {/* Matched Orders */}
                {searchResults.orders.length > 0 && (
                  <div>
                    <p style={{ fontSize: '0.72rem', fontWeight: 700, textTransform: 'uppercase', color: '#22C55E', marginBottom: '6px', display: 'flex', alignItems: 'center', gap: '5px' }}>
                      <ShoppingCart size={13} /> Orders ({searchResults.orders.length})
                    </p>
                    <div style={{ display: 'flex', flexDirection: 'column', gap: '5px' }}>
                      {searchResults.orders.map((ord) => {
                        const oId = ord._id || ord.id || '';
                        return (
                          <div
                            key={oId}
                            onClick={() => handleSelectResult('/orders')}
                            style={{
                              display: 'flex',
                              justifyContent: 'space-between',
                              alignItems: 'center',
                              gap: '10px',
                              padding: '8px 10px',
                              borderRadius: '9px',
                              backgroundColor: 'var(--bg-hover)',
                              cursor: 'pointer',
                            }}
                          >
                            <div style={{ minWidth: 0 }}>
                              <p style={{ fontWeight: 600, fontSize: '0.88rem' }}>
                                #{ord.orderNumber || String(oId).slice(-6)} — {ord.user?.name || ord.shippingAddress?.fullName || 'Customer'}
                              </p>
                              <p style={{ fontSize: '0.75rem', color: 'var(--text-secondary)' }}>
                                Rs. {Number(ord.totalAmount || ord.totalPrice || 0).toLocaleString()} • {ord.status || 'Pending'}
                              </p>
                            </div>
                            <ArrowUpRight size={15} style={{ color: '#22C55E', flexShrink: 0 }} />
                          </div>
                        );
                      })}
                    </div>
                  </div>
                )}

                {/* Matched Customers / Users */}
                {searchResults.users.length > 0 && (
                  <div>
                    <p style={{ fontSize: '0.72rem', fontWeight: 700, textTransform: 'uppercase', color: '#8B5CF6', marginBottom: '6px', display: 'flex', alignItems: 'center', gap: '5px' }}>
                      <Users size={13} /> Customers ({searchResults.users.length})
                    </p>
                    <div style={{ display: 'flex', flexDirection: 'column', gap: '5px' }}>
                      {searchResults.users.map((usr) => {
                        const uId = usr._id || usr.id;
                        return (
                          <div
                            key={uId}
                            onClick={() => handleSelectResult('/users')}
                            style={{
                              display: 'flex',
                              justifyContent: 'space-between',
                              alignItems: 'center',
                              gap: '10px',
                              padding: '8px 10px',
                              borderRadius: '9px',
                              backgroundColor: 'var(--bg-hover)',
                              cursor: 'pointer',
                            }}
                          >
                            <div style={{ minWidth: 0 }}>
                              <p style={{ fontWeight: 600, fontSize: '0.88rem' }}>{usr.name || usr.fullName || 'User'}</p>
                              <p style={{ fontSize: '0.75rem', color: 'var(--text-secondary)', whiteSpace: 'nowrap', overflow: 'hidden', textOverflow: 'ellipsis' }}>
                                {usr.email || usr.phone || ''}
                              </p>
                            </div>
                            <ArrowUpRight size={15} style={{ color: '#8B5CF6', flexShrink: 0 }} />
                          </div>
                        );
                      })}
                    </div>
                  </div>
                )}
              </div>
            )}
          </div>
        )}
      </div>

      {/* Right Actions */}
      <div className="navbar-actions" style={{ display: 'flex', alignItems: 'center', gap: '10px', flexWrap: 'wrap' }}>
        <button className="theme-pill-toggle" onClick={toggleTheme}>
          {theme === 'light' ? (
            <>
              <span className="pill-icon sun">
                <Sun size={15} />
              </span>
              <span>Light Mode</span>
            </>
          ) : (
            <>
              <span className="pill-icon moon">
                <Moon size={15} />
              </span>
              <span>Dark Mode</span>
            </>
          )}
        </button>

        <button className="icon-circle-btn" title="Notifications" onClick={() => navigate('/orders')}>
          <Bell size={19} />
          <span className="notif-dot"></span>
        </button>

        <div className="admin-profile-chip">
          <div className="admin-avatar">OP</div>
          <div className="admin-info">
            <span className="admin-name">{admin?.name || 'Om Parkash'}</span>
            <span className="admin-role">{admin?.role || 'Super Admin'}</span>
          </div>
        </div>
      </div>
    </header>
  );
};

export default TopNavbar;