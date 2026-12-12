import React, { useState, useEffect, useCallback } from 'react';
import { useNavigate } from 'react-router-dom';
import { Plus, Edit, Trash2, RefreshCw, SlidersHorizontal, X, Save } from 'lucide-react';
import DataTable from '../../components/DataTable';
import StatusBadge from '../../components/StatusBadge';
import bookApi from '../../api/bookApi';

const BookList = () => {
  const navigate = useNavigate();

  const apiBaseUrl = import.meta.env.VITE_API_URL || 'http://localhost:5000/api';
  const serverRootUrl = apiBaseUrl.replace(/\/api\/?$/, '');

  const resolveImageUrl = (imgPath) => {
    if (!imgPath) return 'https://via.placeholder.com/40x55?text=Book';
    if (imgPath.startsWith('http://') || imgPath.startsWith('https://')) return imgPath;
    return `${serverRootUrl}${imgPath.startsWith('/') ? '' : '/'}${imgPath}`;
  };

  const [books, setBooks] = useState([]);
  const [loading, setLoading] = useState(true);
  const [syncing, setSyncing] = useState(false);
  const [error, setError] = useState(null);
  const [lastSynced, setLastSynced] = useState(null);

  // Quick Inline Edit Modal States (Real-time price/discount/stock update ke liye)
  const [quickEditBook, setQuickEditBook] = useState(null);
  const [quickForm, setQuickForm] = useState({
    title: '',
    author: '',
    price: '',
    discount: '0',
    stock: '0',
  });
  const [quickSaving, setQuickSaving] = useState(false);

  const fetchBooks = useCallback(async (isBackground = false) => {
    try {
      if (!isBackground) setLoading(true);
      else setSyncing(true);
      setError(null);

      const res = await bookApi.getAll();
      const booksData = Array.isArray(res?.data)
        ? res.data
        : res?.data?.books || res?.data?.data || res?.books || res;

      setBooks(Array.isArray(booksData) ? booksData : []);
      setLastSynced(new Date());
    } catch (err) {
      console.error('FETCH BOOKS ERROR:', err);
      if (!isBackground) {
        setError('Books load karne mein masla ho gaya.');
      }
    } finally {
      setLoading(false);
      setSyncing(false);
    }
  }, []);

  // Initial load + 15-second real-time auto-sync
  useEffect(() => {
    fetchBooks(false);

    const interval = setInterval(() => {
      if (!quickEditBook) {
        fetchBooks(true);
      }
    }, 15000);

    return () => clearInterval(interval);
  }, [fetchBooks, quickEditBook]);

  const handleDelete = async (id) => {
    if (!id) return;
    if (window.confirm('Kya aap waqai is book ko delete karna chahte hain?')) {
      try {
        await bookApi.remove(id);
        setBooks((prev) => prev.filter((b) => (b._id || b.id) !== id));
      } catch {
        alert('Book delete karte waqt error aa gaya.');
      }
    }
  };

  // Quick Edit Modal open karein
  const openQuickEdit = (book) => {
    setQuickEditBook(book);
    setQuickForm({
      title: book.title || '',
      author: book.author || '',
      price: book.price !== undefined ? String(book.price) : '',
      discount: String(book.discount ?? book.discountPercent ?? 0),
      stock: book.stock !== undefined ? String(book.stock) : '0',
    });
  };

  // Quick Edit save karein aur table ko real-time update karein
  const handleQuickSave = async (e) => {
    e.preventDefault();
    if (!quickEditBook) return;
    const bookId = quickEditBook._id || quickEditBook.id;

    try {
      setQuickSaving(true);
      const numericPrice = Number(quickForm.price) || 0;
      const numericDiscount = Math.min(100, Math.max(0, Number(quickForm.discount) || 0));
      const discountedPrice = Number(
        (numericPrice - (numericPrice * numericDiscount) / 100).toFixed(2)
      );

      const updatedPayload = {
        title: quickForm.title.trim(),
        author: quickForm.author.trim(),
        price: numericPrice,
        discount: numericDiscount,
        discountPercent: numericDiscount,
        discountedPrice,
        stock: Number(quickForm.stock) || 0,
      };

      const res = await bookApi.update(bookId, updatedPayload);
      const raw = res?.data || res;
      const savedBook = raw?.book || raw?.data || { ...quickEditBook, ...updatedPayload };

      setBooks((prev) =>
        prev.map((b) => ((b._id || b.id) === bookId ? { ...b, ...savedBook } : b))
      );
      setLastSynced(new Date());
      setQuickEditBook(null);
    } catch {
      alert('Quick update karte waqt error aa gaya.');
    } finally {
      setQuickSaving(false);
    }
  };

  const columns = [
    {
      key: 'coverImage',
      label: 'Photo',
      render: (row) => (
        <img
          src={resolveImageUrl(row.coverImage || row.image)}
          alt={row.title}
          style={{
            width: '40px',
            height: '54px',
            objectFit: 'cover',
            borderRadius: '6px',
            border: '1px solid rgba(148, 163, 184, 0.3)',
          }}
          onError={(e) => {
            e.target.src = 'https://via.placeholder.com/40x55?text=Book';
          }}
        />
      ),
    },
    {
      key: 'title',
      label: 'Book Title',
      render: (row) => (
        <div>
          <div style={{ fontWeight: 600 }}>{row.title}</div>
          <div style={{ fontSize: '0.78rem', color: 'var(--text-secondary)' }}>{row.author}</div>
        </div>
      ),
    },
    {
      key: 'genre',
      label: 'Category',
      render: (row) => <span>{row.genre || row.category || 'General'}</span>,
    },
    {
      key: 'price',
      label: 'Price & Discount',
      render: (row) => {
        const originalPrice = Number(row.price) || 0;
        const discount = Number(row.discount ?? row.discountPercent ?? 0) || 0;
        const salePrice =
          row.discountedPrice !== undefined && row.discountedPrice !== null
            ? Number(row.discountedPrice)
            : Number((originalPrice - (originalPrice * discount) / 100).toFixed(2));

        return (
          <div style={{ display: 'flex', flexDirection: 'column', gap: '2px' }}>
            <div style={{ display: 'flex', alignItems: 'center', gap: '6px', flexWrap: 'wrap' }}>
              <span style={{ fontWeight: 700, color: 'var(--accent-sky, #0284C7)' }}>
                Rs. {discount > 0 ? salePrice.toFixed(2) : originalPrice.toFixed(2)}
              </span>
              {discount > 0 && (
                <span
                  style={{
                    fontSize: '0.7rem',
                    fontWeight: 700,
                    background: 'rgba(245, 158, 11, 0.18)',
                    color: '#D97706',
                    padding: '2px 6px',
                    borderRadius: '6px',
                  }}
                >
                  {discount}% OFF
                </span>
              )}
            </div>
            {discount > 0 && (
              <span
                style={{
                  fontSize: '0.76rem',
                  color: 'var(--text-secondary)',
                  textDecoration: 'line-through',
                }}
              >
                Rs. {originalPrice.toFixed(2)}
              </span>
            )}
          </div>
        );
      },
    },
    { key: 'stock', label: 'Stock Qty' },
    {
      key: 'status',
      label: 'Status',
      render: (row) => {
        const stockStatus =
          row.stock > 10 ? 'In Stock' : row.stock > 0 ? 'Low Stock' : 'Out of Stock';
        return <StatusBadge status={stockStatus} />;
      },
    },
    {
      key: 'actions',
      label: 'Actions',
      render: (row) => {
        const bookId = row._id || row.id;
        return (
          <div style={{ display: 'flex', gap: '6px', flexWrap: 'wrap' }}>
            <button
              type="button"
              title="Quick Edit Price / Discount / Stock"
              className="btn-ocean-secondary"
              style={{ padding: '6px 9px', color: '#0284C7' }}
              onClick={() => openQuickEdit(row)}
            >
              <SlidersHorizontal size={15} />
            </button>
            <button
              type="button"
              title="Full Edit Book"
              className="btn-ocean-secondary"
              style={{ padding: '6px 9px' }}
              onClick={() => navigate(`/books/edit/${bookId}`)}
            >
              <Edit size={15} />
            </button>
            <button
              type="button"
              title="Delete Book"
              className="btn-ocean-secondary"
              style={{ padding: '6px 9px', color: '#EF4444' }}
              onClick={() => handleDelete(bookId)}
            >
              <Trash2 size={15} />
            </button>
          </div>
        );
      },
    },
  ];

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
          <h1 className="page-title">Manage Books</h1>
          <p className="page-subtitle">
            Add, edit, or organize books in your mobile store catalog in real time
            {lastSynced && (
              <span
                style={{
                  display: 'block',
                  fontSize: '0.76rem',
                  color: '#22C55E',
                  marginTop: '2px',
                  fontWeight: 600,
                }}
              >
                ● Live synced at {lastSynced.toLocaleTimeString()}
              </span>
            )}
          </p>
        </div>

        <div style={{ display: 'flex', gap: '10px', flexWrap: 'wrap' }}>
          <button
            type="button"
            onClick={() => fetchBooks(true)}
            disabled={syncing}
            className="btn-ocean-secondary"
            style={{ borderRadius: '999px', padding: '8px 14px', fontSize: '0.84rem' }}
          >
            <RefreshCw size={15} className={syncing ? 'spin' : ''} />
            {syncing ? 'Syncing...' : 'Sync Live'}
          </button>

          <button className="btn-ocean-primary" onClick={() => navigate('/books/new')}>
            <Plus size={18} /> Add New Book
          </button>
        </div>
      </div>

      {error && (
        <div
          style={{
            marginBottom: '16px',
            padding: '12px 16px',
            background: '#fee2e2',
            color: '#b91c1c',
            borderRadius: '10px',
          }}
        >
          {error}
        </div>
      )}

      {loading ? (
        <div
          className="ocean-card"
          style={{ textAlign: 'center', padding: '40px', color: 'var(--text-secondary)' }}
        >
          Loading live books...
        </div>
      ) : (
        <DataTable
          columns={columns}
          data={books}
          searchPlaceholder="Search by title, author, or category..."
        />
      )}

      {/* Real-Time Quick Edit Modal */}
      {quickEditBook && (
        <div
          onClick={() => setQuickEditBook(null)}
          style={{
            position: 'fixed',
            inset: 0,
            background: 'rgba(15, 23, 42, 0.55)',
            backdropFilter: 'blur(3px)',
            display: 'flex',
            alignItems: 'center',
            justifyContent: 'center',
            padding: '16px',
            zIndex: 1000,
          }}
        >
          <form
            onClick={(e) => e.stopPropagation()}
            onSubmit={handleQuickSave}
            className="ocean-card"
            style={{
              width: '100%',
              maxWidth: '460px',
              display: 'flex',
              flexDirection: 'column',
              gap: '14px',
            }}
          >
            <div style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'center' }}>
              <h3 style={{ fontSize: '1.08rem', fontWeight: 700 }}>Quick Live Edit</h3>
              <button
                type="button"
                onClick={() => setQuickEditBook(null)}
                style={{
                  background: 'transparent',
                  border: 'none',
                  color: 'var(--text-secondary)',
                  cursor: 'pointer',
                }}
              >
                <X size={18} />
              </button>
            </div>

            <div>
              <label style={{ display: 'block', fontSize: '0.82rem', fontWeight: 600, marginBottom: '5px' }}>
                Book Title
              </label>
              <input
                className="ocean-input"
                value={quickForm.title}
                onChange={(e) => setQuickForm({ ...quickForm, title: e.target.value })}
                required
              />
            </div>

            <div>
              <label style={{ display: 'block', fontSize: '0.82rem', fontWeight: 600, marginBottom: '5px' }}>
                Author
              </label>
              <input
                className="ocean-input"
                value={quickForm.author}
                onChange={(e) => setQuickForm({ ...quickForm, author: e.target.value })}
                required
              />
            </div>

            <div
              style={{
                display: 'grid',
                gridTemplateColumns: 'repeat(auto-fit, minmax(120px, 1fr))',
                gap: '12px',
              }}
            >
              <div>
                <label style={{ display: 'block', fontSize: '0.82rem', fontWeight: 600, marginBottom: '5px' }}>
                  Price (Rs.)
                </label>
                <input
                  type="number"
                  min="0"
                  step="0.01"
                  className="ocean-input"
                  value={quickForm.price}
                  onChange={(e) => setQuickForm({ ...quickForm, price: e.target.value })}
                  required
                />
              </div>

              <div>
                <label style={{ display: 'block', fontSize: '0.82rem', fontWeight: 600, marginBottom: '5px' }}>
                  Discount (%)
                </label>
                <input
                  type="number"
                  min="0"
                  max="100"
                  className="ocean-input"
                  value={quickForm.discount}
                  onChange={(e) => setQuickForm({ ...quickForm, discount: e.target.value })}
                />
              </div>

              <div>
                <label style={{ display: 'block', fontSize: '0.82rem', fontWeight: 600, marginBottom: '5px' }}>
                  Stock Qty
                </label>
                <input
                  type="number"
                  min="0"
                  className="ocean-input"
                  value={quickForm.stock}
                  onChange={(e) => setQuickForm({ ...quickForm, stock: e.target.value })}
                />
              </div>
            </div>

            <div style={{ display: 'flex', justifyContent: 'flex-end', gap: '10px', marginTop: '6px' }}>
              <button
                type="button"
                className="btn-ocean-secondary"
                onClick={() => setQuickEditBook(null)}
              >
                Cancel
              </button>
              <button
                type="submit"
                disabled={quickSaving}
                className="btn-ocean-primary"
              >
                <Save size={15} /> {quickSaving ? 'Updating...' : 'Save Live'}
              </button>
            </div>
          </form>
        </div>
      )}
    </div>
  );
};

export default BookList;