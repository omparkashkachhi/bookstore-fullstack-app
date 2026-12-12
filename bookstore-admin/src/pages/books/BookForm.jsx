import React, { useState, useEffect, useCallback } from 'react';
import { useNavigate, useParams } from 'react-router-dom';
import { ArrowLeft, Save, RefreshCw, Image as ImageIcon } from 'lucide-react';
import bookApi from '../../api/bookApi';
import axios from 'axios';

const DEFAULT_CATEGORIES = [
  'Fiction',
  'Science',
  'Technology',
  'Self Help',
  'Business',
  'History',
  'Biography',
];

const BookForm = () => {
  const { id } = useParams();
  const navigate = useNavigate();
  const isEditing = Boolean(id);

  const apiBaseUrl = import.meta.env.VITE_API_URL || 'http://localhost:5000/api';
  const serverRootUrl = apiBaseUrl.replace(/\/api\/?$/, '');

  const resolveImageUrl = (imgPath) => {
    if (!imgPath) return '';
    if (
      imgPath.startsWith('blob:') ||
      imgPath.startsWith('http://') ||
      imgPath.startsWith('https://')
    ) {
      return imgPath;
    }
    return `${serverRootUrl}${imgPath.startsWith('/') ? '' : '/'}${imgPath}`;
  };

  const [form, setForm] = useState({
    title: '',
    author: '',
    category: 'Self Help',
    price: '',
    discount: '0',
    discountedPrice: '',
    stock: '10',
    description: '',
    coverImage: '',
  });

  const [categories, setCategories] = useState(DEFAULT_CATEGORIES);
  const [uploadingImg, setUploadingImg] = useState(false);
  const [loading, setLoading] = useState(false);
  const [syncing, setSyncing] = useState(false);
  const [error, setError] = useState(null);
  const [lastSynced, setLastSynced] = useState(null);

  // Price aur Discount se Discounted Price nikalne ka helper
  const calcDiscounted = (priceVal, discVal) => {
    const p = Number(priceVal) || 0;
    const d = Math.min(100, Math.max(0, Number(discVal) || 0));
    if (p <= 0) return '';
    return (p - (p * d) / 100).toFixed(2);
  };

  // Price change hone par discountedPrice auto-update karein
  const handlePriceChange = (val) => {
    setForm((prev) => ({
      ...prev,
      price: val,
      discountedPrice: calcDiscounted(val, prev.discount),
    }));
  };

  // Discount (%) change hone par discountedPrice auto-update karein
  const handleDiscountPercentChange = (val) => {
    const clamped = Math.min(100, Math.max(0, Number(val) || 0));
    setForm((prev) => ({
      ...prev,
      discount: val === '' ? '' : String(clamped),
      discountedPrice: calcDiscounted(prev.price, val === '' ? 0 : clamped),
    }));
  };

  // Discounted Price (Rs.) direct change hone par Discount (%) auto-calculate karein
  const handleDiscountedPriceChange = (val) => {
    setForm((prev) => {
      const p = Number(prev.price) || 0;
      const saleP = Number(val);
      if (val === '' || isNaN(saleP)) {
        return { ...prev, discountedPrice: val, discount: '0' };
      }
      if (p > 0) {
        const pct = Math.min(100, Math.max(0, Math.round(((p - saleP) / p) * 100)));
        return { ...prev, discountedPrice: val, discount: String(pct) };
      }
      return { ...prev, discountedPrice: val };
    });
  };

  // Live Categories fetch karne ka helper
  const fetchLiveCategories = useCallback(async () => {
    try {
      const token = localStorage.getItem('token') || '';
      const res = await axios.get(`${apiBaseUrl}/categories`, {
        headers: token ? { Authorization: `Bearer ${token}` } : {},
      });
      const raw = res?.data || res;
      const list = Array.isArray(raw)
        ? raw
        : Array.isArray(raw?.categories)
          ? raw.categories
          : Array.isArray(raw?.data)
            ? raw.data
            : [];

      const names = list
        .map((c) => (typeof c === 'string' ? c : c?.name || c?.title))
        .filter(Boolean);

      if (names.length > 0) {
        setCategories([...new Set([...names, ...DEFAULT_CATEGORIES])]);
      }
    } catch {
      // Fallback default categories remain active
    }
  }, [apiBaseUrl]);

  // Edit mode mein book details fetch karne ka function
  const fetchBookDetails = useCallback(
    async (isBackground = false) => {
      if (!id) return;
      try {
        if (!isBackground) setLoading(true);
        else setSyncing(true);
        setError(null);

        const res = await bookApi.getById(id);
        const raw = res?.data || res;
        const book = raw?.book || raw?.data || raw || {};
        const catValue =
          typeof book.category === 'object'
            ? book.category?.name
            : book.category || book.genre || 'Self Help';

        const basePrice = book.price !== undefined && book.price !== null ? Number(book.price) : '';
        const rawDisc =
          book.discount !== undefined && book.discount !== null
            ? Number(book.discount)
            : book.discountPercent !== undefined && book.discountPercent !== null
              ? Number(book.discountPercent)
              : 0;

        const computedSalePrice =
          book.discountedPrice !== undefined && book.discountedPrice !== null
            ? String(book.discountedPrice)
            : basePrice !== ''
              ? calcDiscounted(basePrice, rawDisc)
              : '';

        setForm((prev) => {
          const nextCover = uploadingImg ? prev.coverImage : book.coverImage || book.image || '';
          return {
            title: book.title || '',
            author: book.author || '',
            category: catValue || 'Self Help',
            price: basePrice !== '' ? String(basePrice) : '',
            discount: String(rawDisc),
            discountedPrice: computedSalePrice,
            stock: book.stock !== undefined && book.stock !== null ? String(book.stock) : '10',
            description: book.description || '',
            coverImage: nextCover,
          };
        });

        setLastSynced(new Date());
      } catch (err) {
        console.error('FETCH BOOK ERROR:', err);
        if (!isBackground) {
          setError('Book ki details load karne mein error aa gaya.');
        }
      } finally {
        setLoading(false);
        setSyncing(false);
      }
    },
    [id, uploadingImg]
  );

  // Initial load + 15-second real-time polling
  useEffect(() => {
    fetchLiveCategories();
    if (isEditing) {
      fetchBookDetails(false);
    }

    const interval = setInterval(() => {
      fetchLiveCategories();
      if (isEditing && !loading && !uploadingImg) {
        fetchBookDetails(true);
      }
    }, 15000);

    return () => clearInterval(interval);
  }, [isEditing, fetchLiveCategories, fetchBookDetails, loading, uploadingImg]);

  // File Picker se image select hone par server par upload karne ka function
  const handleImageChange = async (e) => {
    const file = e.target.files?.[0];
    if (!file) return;

    if (!file.type.startsWith('image/')) {
      setError('Sirf image file (JPG, PNG, WEBP) select karein.');
      return;
    }

    const formData = new FormData();
    formData.append('image', file);

    try {
      setUploadingImg(true);
      setError(null);

      const token = localStorage.getItem('token') || '';
      const res = await axios.post(`${apiBaseUrl}/upload`, formData, {
        headers: {
          'Content-Type': 'multipart/form-data',
          ...(token ? { Authorization: `Bearer ${token}` } : {}),
        },
      });

      const imagePath =
        res?.data?.filePath || res?.data?.url || res?.data?.imageUrl || res?.data || '';
      setForm((prev) => ({ ...prev, coverImage: imagePath }));
      setLastSynced(new Date());
    } catch (err) {
      console.error('Image upload error:', err);
      setError(
        err?.response?.data?.message ||
        'Image upload karte waqt masla ho gaya. Dobara koshish karein.'
      );
    } finally {
      setUploadingImg(false);
    }
  };

  const handleSubmit = async (e) => {
    e.preventDefault();
    try {
      setLoading(true);
      setError(null);

      const numericPrice = Number(form.price) || 0;
      const numericDiscount = Math.min(100, Math.max(0, Number(form.discount) || 0));
      const numericDiscountedPrice =
        form.discountedPrice !== '' && !isNaN(Number(form.discountedPrice))
          ? Number(Number(form.discountedPrice).toFixed(2))
          : Number((numericPrice - (numericPrice * numericDiscount) / 100).toFixed(2));

      const submitData = {
        ...form,
        title: form.title.trim(),
        author: form.author.trim(),
        category: form.category,
        genre: form.category,
        price: numericPrice,
        originalPrice: numericPrice,
        discount: numericDiscount,
        discountPercent: numericDiscount,
        discountedPrice: numericDiscountedPrice,
        stock: Number(form.stock) || 0,
        description: form.description.trim(),
      };

      if (isEditing) {
        await bookApi.update(id, submitData);
      } else {
        await bookApi.create(submitData);
      }

      navigate('/books');
    } catch (err) {
      console.error('SAVE BOOK ERROR:', err);
      setError(
        err?.response?.data?.message ||
        'Book save karte waqt masla pesh aaya. Dobara koshish karein.'
      );
    } finally {
      setLoading(false);
    }
  };

  const previewSrc = resolveImageUrl(form.coverImage);
  const numericPrice = Number(form.price) || 0;
  const numericDiscount = Math.min(100, Math.max(0, Number(form.discount) || 0));
  const finalSalePrice =
    form.discountedPrice !== '' && !isNaN(Number(form.discountedPrice))
      ? Number(form.discountedPrice)
      : numericPrice - (numericPrice * numericDiscount) / 100;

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
        <div style={{ display: 'flex', alignItems: 'center', gap: '12px', minWidth: 0 }}>
          <button
            type="button"
            className="btn-ocean-secondary"
            onClick={() => navigate('/books')}
            style={{ padding: '8px 12px', flexShrink: 0 }}
          >
            <ArrowLeft size={18} />
          </button>
          <div style={{ minWidth: 0 }}>
            <h1 className="page-title">{isEditing ? 'Edit Book' : 'Add New Book'}</h1>
            <p className="page-subtitle">
              Fill in book details, pricing & discount in Rs., and upload cover image in real time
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
        </div>

        <button
          type="button"
          onClick={() => {
            fetchLiveCategories();
            if (isEditing) fetchBookDetails(true);
          }}
          disabled={syncing}
          className="btn-ocean-secondary"
          style={{ padding: '8px 14px', fontSize: '0.82rem', borderRadius: '999px' }}
        >
          <RefreshCw size={14} className={syncing ? 'spin' : ''} />
          {syncing ? 'Syncing...' : 'Sync Live'}
        </button>
      </div>

      {error && (
        <div
          style={{
            marginBottom: '16px',
            padding: '12px 16px',
            background: '#fee2e2',
            color: '#b91c1c',
            borderRadius: '10px',
            fontSize: '0.9rem',
            maxWidth: '860px',
          }}
        >
          {error}
        </div>
      )}

      <form
        onSubmit={handleSubmit}
        className="ocean-card"
        style={{ maxWidth: '860px', width: '100%' }}
      >
        {/* Responsive Fields Grid */}
        <div
          style={{
            display: 'grid',
            gridTemplateColumns: 'repeat(auto-fit, minmax(min(100%, 240px), 1fr))',
            gap: '18px',
            marginBottom: '18px',
          }}
        >
          <div>
            <label style={{ display: 'block', fontSize: '0.84rem', marginBottom: '6px', fontWeight: 600 }}>
              Book Title *
            </label>
            <input
              className="ocean-input"
              placeholder="e.g., Think and Grow Rich"
              value={form.title}
              onChange={(e) => setForm({ ...form, title: e.target.value })}
              required
            />
          </div>

          <div>
            <label style={{ display: 'block', fontSize: '0.84rem', marginBottom: '6px', fontWeight: 600 }}>
              Author Name *
            </label>
            <input
              className="ocean-input"
              placeholder="e.g., Napoleon Hill"
              value={form.author}
              onChange={(e) => setForm({ ...form, author: e.target.value })}
              required
            />
          </div>

          <div>
            <label style={{ display: 'block', fontSize: '0.84rem', marginBottom: '6px', fontWeight: 600 }}>
              Category / Genre
            </label>
            <select
              className="ocean-select"
              value={form.category}
              onChange={(e) => setForm({ ...form, category: e.target.value })}
            >
              {categories.map((cat) => (
                <option key={cat} value={cat}>
                  {cat}
                </option>
              ))}
            </select>
          </div>

          <div>
            <label style={{ display: 'block', fontSize: '0.84rem', marginBottom: '6px', fontWeight: 600 }}>
              Original Price (Rs.) *
            </label>
            <input
              type="number"
              min="0"
              step="0.01"
              className="ocean-input"
              placeholder="1500"
              value={form.price}
              onChange={(e) => handlePriceChange(e.target.value)}
              required
            />
          </div>

          <div>
            <label style={{ display: 'block', fontSize: '0.84rem', marginBottom: '6px', fontWeight: 600 }}>
              Discount (%)
            </label>
            <input
              type="number"
              min="0"
              max="100"
              step="1"
              className="ocean-input"
              placeholder="0"
              value={form.discount}
              onChange={(e) => handleDiscountPercentChange(e.target.value)}
            />
          </div>

          <div>
            <label style={{ display: 'block', fontSize: '0.84rem', marginBottom: '6px', fontWeight: 600 }}>
              Discounted Price (Rs.)
            </label>
            <input
              type="number"
              min="0"
              step="0.01"
              className="ocean-input"
              placeholder="Auto-calculated or enter sale price"
              value={form.discountedPrice}
              onChange={(e) => handleDiscountedPriceChange(e.target.value)}
            />
          </div>

          <div>
            <label style={{ display: 'block', fontSize: '0.84rem', marginBottom: '6px', fontWeight: 600 }}>
              Stock Quantity
            </label>
            <input
              type="number"
              min="0"
              className="ocean-input"
              value={form.stock}
              onChange={(e) => setForm({ ...form, stock: e.target.value })}
            />
          </div>
        </div>

        {/* Live Price & Discount Summary Preview */}
        {numericPrice > 0 && (
          <div
            style={{
              marginBottom: '18px',
              padding: '12px 16px',
              borderRadius: '10px',
              background: 'var(--bg-hover, rgba(14, 165, 233, 0.08))',
              border: '1px solid var(--border-color, rgba(148, 163, 184, 0.25))',
              display: 'flex',
              flexWrap: 'wrap',
              gap: '16px',
              alignItems: 'center',
              fontSize: '0.86rem',
            }}
          >
            <span>
              <strong>Original Price:</strong> Rs. {numericPrice.toFixed(2)}
            </span>
            <span>
              <strong>Discount:</strong> {numericDiscount}% OFF
            </span>
            <span style={{ color: '#0284C7', fontWeight: 700 }}>
              App Sale Price: Rs. {Math.max(0, finalSalePrice).toFixed(2)}
            </span>
          </div>
        )}

        {/* File Picker & Cover Image Upload Section with Live Preview */}
        <div style={{ marginBottom: '18px' }}>
          <label style={{ display: 'block', fontSize: '0.84rem', marginBottom: '6px', fontWeight: 600 }}>
            Upload Cover Image (PC / Gallery File Picker)
          </label>
          <div
            style={{
              display: 'flex',
              gap: '12px',
              alignItems: 'center',
              flexWrap: 'wrap',
            }}
          >
            <input
              type="file"
              accept="image/*"
              className="ocean-input"
              onChange={handleImageChange}
              style={{ flex: '1 1 240px', padding: '8px' }}
            />
            {uploadingImg && (
              <span style={{ fontSize: '0.85rem', color: '#0284C7', fontWeight: 600 }}>
                Uploading live...
              </span>
            )}
          </div>

          {previewSrc && (
            <div
              style={{
                marginTop: '12px',
                display: 'flex',
                alignItems: 'center',
                gap: '14px',
                flexWrap: 'wrap',
                padding: '10px',
                borderRadius: '10px',
                background: 'var(--bg-hover, rgba(148, 163, 184, 0.08))',
              }}
            >
              <img
                src={previewSrc}
                alt="Book Cover Preview"
                style={{
                  width: '58px',
                  height: '78px',
                  objectFit: 'cover',
                  borderRadius: '8px',
                  border: '1px solid rgba(148, 163, 184, 0.3)',
                }}
              />
              <div style={{ minWidth: 0, flex: 1 }}>
                <span
                  style={{
                    fontSize: '0.78rem',
                    fontWeight: 600,
                    color: '#0284C7',
                    display: 'inline-flex',
                    alignItems: 'center',
                    gap: '4px',
                  }}
                >
                  <ImageIcon size={14} /> Live Cover Preview
                </span>
                <div
                  style={{
                    fontSize: '0.78rem',
                    color: 'var(--text-secondary)',
                    marginTop: '3px',
                    wordBreak: 'break-all',
                  }}
                >
                  Path: <code>{form.coverImage}</code>
                </div>
              </div>
            </div>
          )}
        </div>

        {/* Description */}
        <div style={{ marginBottom: '22px' }}>
          <label style={{ display: 'block', fontSize: '0.84rem', marginBottom: '6px', fontWeight: 600 }}>
            Description
          </label>
          <textarea
            rows="4"
            className="ocean-textarea"
            placeholder="Write a brief summary of the book..."
            value={form.description}
            onChange={(e) => setForm({ ...form, description: e.target.value })}
          />
        </div>

        {/* Responsive Action Buttons */}
        <div
          style={{
            display: 'flex',
            justifyContent: 'flex-end',
            gap: '12px',
            flexWrap: 'wrap',
          }}
        >
          <button
            type="button"
            className="btn-ocean-secondary"
            onClick={() => navigate('/books')}
            style={{ flex: '0 1 auto' }}
          >
            Cancel
          </button>
          <button
            type="submit"
            disabled={loading || uploadingImg}
            className="btn-ocean-gold"
            style={{ borderRadius: 'var(--radius-md)', justifyContent: 'center' }}
          >
            <Save size={16} />{' '}
            {loading ? 'Saving...' : isEditing ? 'Update Book' : 'Save Book'}
          </button>
        </div>
      </form>
    </div>
  );
};

export default BookForm;