import React, { useState, useEffect, useCallback, useRef } from 'react';
import {
  Sparkles,
  Plus,
  Trash2,
  Tag,
  RefreshCw,
  Pencil,
  Check,
  X,
  ImagePlus,
} from 'lucide-react';
import bannerApi from '../../api/bannerApi';

const Banners = () => {
  const fileInputRef = useRef(null);

  const [banners, setBanners] = useState([]);
  const [editingId, setEditingId] = useState(null);
  const [title, setTitle] = useState('');
  const [subtitle, setSubtitle] = useState('');
  const [discountText, setDiscountText] = useState('');
  const [badge, setBadge] = useState('Shop Now →');

  // PC / Gallery Image Upload States
  const [imageFile, setImageFile] = useState(null);
  const [imagePreview, setImagePreview] = useState('');
  const [existingImageUrl, setExistingImageUrl] = useState('');

  const [loading, setLoading] = useState(true);
  const [submitting, setSubmitting] = useState(false);
  const [error, setError] = useState(null);

  const apiBaseUrl = import.meta.env.VITE_API_URL || 'http://localhost:5000/api';
  const serverRootUrl = apiBaseUrl.replace(/\/api\/?$/, '');

  const resolveImageUrl = (imgPath) => {
    if (!imgPath) return '';
    const cleanPath = String(imgPath).replace(/\\/g, '/').trim();
    if (
      cleanPath.startsWith('blob:') ||
      cleanPath.startsWith('data:image/') ||
      cleanPath.startsWith('http://') ||
      cleanPath.startsWith('https://')
    ) {
      return cleanPath;
    }
    const normalized = cleanPath.startsWith('/') ? cleanPath : `/${cleanPath}`;
    return `${serverRootUrl}${normalized}`;
  };

  // Upload response se image path nikalne ka helper
  const extractUploadedPath = (payload) => {
    if (!payload) return '';
    if (typeof payload === 'string') return payload;
    const nested = payload.data || payload.file || payload;
    return (
      payload.filePath ||
      payload.url ||
      payload.imageUrl ||
      payload.image ||
      payload.path ||
      nested?.filePath ||
      nested?.url ||
      nested?.imageUrl ||
      nested?.image ||
      nested?.path ||
      ''
    );
  };

  // Helper: Response mein se safe banners array nikalne ke liye
  const extractBanners = (res) => {
    const raw = res?.data || res;
    if (Array.isArray(raw)) return raw;
    if (Array.isArray(raw?.banners)) return raw.banners;
    if (Array.isArray(raw?.data)) return raw.data;
    return [];
  };

  const fetchBanners = useCallback(async (silent = false) => {
    try {
      if (!silent) setLoading(true);
      setError(null);
      const res = await bannerApi.getAll();
      setBanners(extractBanners(res));
    } catch (err) {
      console.error('FETCH BANNERS ERROR:', err);
      if (!silent) {
        setError('Banners load karne mein masla ho gaya. Server check karein.');
      }
    } finally {
      setLoading(false);
    }
  }, []);

  useEffect(() => {
    fetchBanners(false);
    // Real-time auto sync har 15 seconds baad
    const timer = setInterval(() => fetchBanners(true), 15000);
    return () => clearInterval(timer);
  }, [fetchBanners]);

  // PC / Gallery se image select karne ka handler
  const handleFileChange = (e) => {
    const file = e.target.files?.[0];
    if (!file) return;

    if (!file.type.startsWith('image/')) {
      setError('Sirf image file (JPG, PNG, WEBP) select karein.');
      return;
    }

    if (file.size > 5 * 1024 * 1024) {
      setError('Image size 5MB se kam hona chahiye.');
      return;
    }

    if (imagePreview && imagePreview.startsWith('blob:')) {
      URL.revokeObjectURL(imagePreview);
    }

    setError(null);
    setImageFile(file);
    const previewUrl = URL.createObjectURL(file);
    setImagePreview(previewUrl);
  };

  const clearSelectedImage = () => {
    if (imagePreview && imagePreview.startsWith('blob:')) {
      URL.revokeObjectURL(imagePreview);
    }
    setImageFile(null);
    setImagePreview('');
    setExistingImageUrl('');
    if (fileInputRef.current) {
      fileInputRef.current.value = '';
    }
  };

  // Edit button click karne par form mein banner data load karein
  const handleStartEdit = (banner) => {
    const id = banner._id || banner.id;
    const currentImg = banner.imageUrl || banner.image || '';
    if (imagePreview && imagePreview.startsWith('blob:')) {
      URL.revokeObjectURL(imagePreview);
    }
    setEditingId(id);
    setTitle(banner.title || '');
    setSubtitle(banner.subtitle || '');
    setDiscountText(banner.discountText || '');
    setBadge(banner.badge || banner.buttonText || 'Shop Now →');
    setImageFile(null);
    setExistingImageUrl(currentImg);
    setImagePreview(currentImg ? resolveImageUrl(currentImg) : '');
    if (fileInputRef.current) {
      fileInputRef.current.value = '';
    }
    setError(null);
    window.scrollTo({ top: 0, behavior: 'smooth' });
  };

  // Form reset aur edit mode exit
  const handleCancelEdit = () => {
    setEditingId(null);
    setTitle('');
    setSubtitle('');
    setDiscountText('');
    setBadge('Shop Now →');
    clearSelectedImage();
    setError(null);
  };

  // Selected image ko backend /api/upload par upload karke path lena
  const uploadBannerImage = async () => {
    if (!imageFile) return existingImageUrl || '';

    const formData = new FormData();
    formData.append('image', imageFile);

    const token = localStorage.getItem('token') || '';
    const res = await fetch(`${apiBaseUrl}/upload`, {
      method: 'POST',
      headers: token ? { Authorization: `Bearer ${token}` } : {},
      body: formData,
    });

    const data = await res.json().catch(() => ({}));
    if (!res.ok) {
      throw new Error(data.message || `Banner image upload fail ho gayi (${res.status}).`);
    }

    const uploadedPath = extractUploadedPath(data);
    if (!uploadedPath) {
      throw new Error('Server ne upload ke baad image path wapas nahi bheja.');
    }

    return String(uploadedPath).replace(/\\/g, '/');
  };

  const handleSubmit = async (e) => {
    e.preventDefault();
    if (!title.trim() || submitting) return;

    try {
      setSubmitting(true);
      setError(null);

      const uploadedImagePath = await uploadBannerImage();
      const token = localStorage.getItem('token') || '';

      const bannerPayload = {
        title: title.trim(),
        subtitle: subtitle.trim(),
        discountText: discountText.trim(),
        badge: badge.trim() || 'Shop Now →',
        buttonText: badge.trim() || 'Shop Now →',
        imageUrl: uploadedImagePath,
        image: uploadedImagePath,
        active: true,
        isActive: true,
      };

      if (editingId) {
        let updatedBanner;
        if (typeof bannerApi.update === 'function') {
          const res = await bannerApi.update(editingId, bannerPayload);
          const raw = res?.data || res;
          updatedBanner = raw?.banner || raw?.data || { ...bannerPayload, _id: editingId };
        } else {
          const headers = {
            'Content-Type': 'application/json',
            ...(token ? { Authorization: `Bearer ${token}` } : {}),
          };
          let response = await fetch(`${apiBaseUrl}/banners/${editingId}`, {
            method: 'PUT',
            headers,
            body: JSON.stringify(bannerPayload),
          });
          if (response.status === 404 || response.status === 405) {
            response = await fetch(`${apiBaseUrl}/banners/${editingId}`, {
              method: 'PATCH',
              headers,
              body: JSON.stringify(bannerPayload),
            });
          }
          const data = await response.json().catch(() => ({}));
          if (!response.ok) throw new Error(data.message || 'Update failed');
          updatedBanner = data?.banner || data?.data || { ...bannerPayload, _id: editingId };
        }

        const finalImg =
          updatedBanner?.imageUrl || updatedBanner?.image || uploadedImagePath || '';
        const mergedUpdated = {
          ...bannerPayload,
          ...updatedBanner,
          _id: updatedBanner?._id || updatedBanner?.id || editingId,
          imageUrl: finalImg,
          image: finalImg,
        };

        setBanners((prev) =>
          prev.map((b) => ((b._id || b.id) === editingId ? mergedUpdated : b))
        );
        handleCancelEdit();
        await fetchBanners(true);
      } else {
        const res = await bannerApi.create(bannerPayload);
        const raw = res?.data || res;
        const savedBanner = raw?.banner || raw?.data || raw;

        const mergedCreated = {
          ...bannerPayload,
          ...savedBanner,
          imageUrl: savedBanner?.imageUrl || savedBanner?.image || uploadedImagePath,
          image: savedBanner?.image || savedBanner?.imageUrl || uploadedImagePath,
        };

        setBanners((prev) => [mergedCreated, ...prev]);
        handleCancelEdit();
        await fetchBanners(true);
      }
    } catch (err) {
      console.error('SAVE BANNER ERROR:', err);
      setError(
        err?.response?.data?.message || err.message || 'Banner save karte waqt error aa gaya.'
      );
    } finally {
      setSubmitting(false);
    }
  };

  const handleDelete = async (id) => {
    if (!id) return;
    if (window.confirm('Kya aap waqai is banner ko delete karna chahte hain?')) {
      try {
        await bannerApi.remove(id);
        setBanners((prev) => prev.filter((b) => (b._id || b.id) !== id));
        if (editingId === id) handleCancelEdit();
      } catch (err) {
        console.error('DELETE BANNER ERROR:', err);
        setError('Banner delete karte waqt error aa gaya.');
      }
    }
  };

  return (
    <div style={{ width: '100%' }}>
      {/* Header */}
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
          <h1 className="page-title">Home Screen Sale Banners</h1>
          <p className="page-subtitle">
            Upload direct banner images from PC/Gallery, edit, or publish live offers in real time
          </p>
        </div>
        <button
          type="button"
          onClick={() => fetchBanners(false)}
          className="btn-ocean-primary"
          style={{ padding: '8px 14px', fontSize: '0.82rem' }}
        >
          <RefreshCw size={14} /> Sync Live
        </button>
      </div>

      {error && (
        <div
          style={{
            marginBottom: '16px',
            padding: '12px 16px',
            background: '#fee2e2',
            color: '#b91c1c',
            borderRadius: '8px',
            fontSize: '0.9rem',
          }}
        >
          {error}
        </div>
      )}

      {/* Responsive Grid (Mobile + Desktop) */}
      <div
        style={{
          display: 'grid',
          gridTemplateColumns: 'repeat(auto-fit, minmax(min(100%, 330px), 1fr))',
          gap: '22px',
          alignItems: 'start',
        }}
      >
        {/* Left: Create / Edit Promo Banner Form with Direct PC/Gallery Picker */}
        <form
          onSubmit={handleSubmit}
          className="ocean-card"
          style={{ display: 'flex', flexDirection: 'column', gap: '14px' }}
        >
          <div style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'center', gap: '8px' }}>
            <h3 style={{ fontSize: '1.08rem', fontWeight: 700, marginBottom: '2px' }}>
              {editingId ? 'Edit Sale Banner' : 'Create Promo / Discount Banner'}
            </h3>
            {editingId && (
              <span
                style={{
                  fontSize: '0.72rem',
                  background: '#FEF3C7',
                  color: '#B45309',
                  padding: '3px 8px',
                  borderRadius: '6px',
                  fontWeight: 600,
                }}
              >
                Editing Mode
              </span>
            )}
          </div>

          {/* Direct PC / Gallery Banner Image Picker */}
          <div>
            <label style={{ display: 'block', fontSize: '0.82rem', fontWeight: 600, marginBottom: '6px' }}>
              Banner Image (From PC / Gallery)
            </label>

            <input
              ref={fileInputRef}
              type="file"
              accept="image/*"
              onChange={handleFileChange}
              style={{ display: 'none' }}
            />

            {imagePreview ? (
              <div
                style={{
                  position: 'relative',
                  borderRadius: '12px',
                  overflow: 'hidden',
                  border: '1px solid var(--border-color, rgba(148, 163, 184, 0.3))',
                }}
              >
                <img
                  src={imagePreview}
                  alt="Banner Preview"
                  style={{
                    width: '100%',
                    height: '150px',
                    objectFit: 'cover',
                    display: 'block',
                  }}
                />
                <div
                  style={{
                    position: 'absolute',
                    top: '8px',
                    right: '8px',
                    display: 'flex',
                    gap: '6px',
                  }}
                >
                  <button
                    type="button"
                    onClick={() => fileInputRef.current?.click()}
                    style={{
                      padding: '5px 10px',
                      borderRadius: '8px',
                      border: 'none',
                      background: 'rgba(15, 23, 42, 0.78)',
                      color: '#fff',
                      fontSize: '0.75rem',
                      fontWeight: 600,
                      cursor: 'pointer',
                    }}
                  >
                    Change
                  </button>
                  <button
                    type="button"
                    onClick={clearSelectedImage}
                    title="Remove image"
                    style={{
                      width: '28px',
                      height: '28px',
                      borderRadius: '8px',
                      border: 'none',
                      background: 'rgba(220, 38, 38, 0.88)',
                      color: '#fff',
                      display: 'flex',
                      alignItems: 'center',
                      justifyContent: 'center',
                      cursor: 'pointer',
                    }}
                  >
                    <X size={14} />
                  </button>
                </div>
              </div>
            ) : (
              <button
                type="button"
                onClick={() => fileInputRef.current?.click()}
                style={{
                  width: '100%',
                  padding: '18px 14px',
                  borderRadius: '12px',
                  border: '1.5px dashed #0EA5E9',
                  background: 'var(--bg-hover, rgba(14, 165, 233, 0.06))',
                  color: 'var(--text-primary)',
                  display: 'flex',
                  flexDirection: 'column',
                  alignItems: 'center',
                  justifyContent: 'center',
                  gap: '6px',
                  cursor: 'pointer',
                  fontSize: '0.85rem',
                  fontWeight: 600,
                }}
              >
                <ImagePlus size={22} style={{ color: '#0284C7' }} />
                <span>Click to Choose Banner from PC / Gallery</span>
                <span style={{ fontSize: '0.74rem', color: 'var(--text-secondary)', fontWeight: 400 }}>
                  PNG, JPG, WEBP (Max 5MB)
                </span>
              </button>
            )}
          </div>

          <div>
            <label style={{ display: 'block', fontSize: '0.82rem', fontWeight: 600, marginBottom: '6px' }}>
              Banner Headline *
            </label>
            <input
              className="ocean-input"
              placeholder="e.g., Mega Eid & Winter Book Sale"
              value={title}
              onChange={(e) => setTitle(e.target.value)}
              required
            />
          </div>

          <div>
            <label style={{ display: 'block', fontSize: '0.82rem', fontWeight: 600, marginBottom: '6px' }}>
              Discount Offer Tag (Optional)
            </label>
            <input
              className="ocean-input"
              placeholder="e.g., FLAT 50% OFF or Rs. 500 Discount"
              value={discountText}
              onChange={(e) => setDiscountText(e.target.value)}
            />
          </div>

          <div>
            <label style={{ display: 'block', fontSize: '0.82rem', fontWeight: 600, marginBottom: '6px' }}>
              Offer Subtitle *
            </label>
            <input
              className="ocean-input"
              placeholder="e.g., On all Programming & Academic Books"
              value={subtitle}
              onChange={(e) => setSubtitle(e.target.value)}
              required
            />
          </div>

          <div>
            <label style={{ display: 'block', fontSize: '0.82rem', fontWeight: 600, marginBottom: '6px' }}>
              Button Text
            </label>
            <input
              className="ocean-input"
              placeholder="e.g., Shop Now →"
              value={badge}
              onChange={(e) => setBadge(e.target.value)}
            />
          </div>

          <div style={{ display: 'flex', gap: '10px', flexWrap: 'wrap', marginTop: '4px' }}>
            <button
              type="submit"
              disabled={submitting}
              className="btn-ocean-primary"
              style={{ flex: 1, justifyContent: 'center', minWidth: '150px' }}
            >
              {editingId ? <Check size={17} /> : <Plus size={17} />}
              {submitting
                ? 'Saving...'
                : editingId
                  ? 'Update Banner'
                  : 'Publish Live Banner'}
            </button>

            {editingId && (
              <button
                type="button"
                onClick={handleCancelEdit}
                style={{
                  display: 'inline-flex',
                  alignItems: 'center',
                  gap: '5px',
                  padding: '10px 14px',
                  borderRadius: '10px',
                  border: '1px solid #CBD5E1',
                  background: '#F8FAFC',
                  color: '#334155',
                  fontWeight: 600,
                  cursor: 'pointer',
                }}
              >
                <X size={16} /> Cancel
              </button>
            )}
          </div>
        </form>

        {/* Right: Active Banners List from Database */}
        <div style={{ display: 'flex', flexDirection: 'column', gap: '16px' }}>
          {loading ? (
            <div className="ocean-card" style={{ textAlign: 'center', padding: '28px', color: 'var(--text-secondary)' }}>
              Loading live banners...
            </div>
          ) : banners.length === 0 ? (
            <div className="ocean-card" style={{ textAlign: 'center', padding: '28px', color: 'var(--text-secondary)' }}>
              Abhi tak koi active banner mojood nahi hai. Left form se naya banner publish karein!
            </div>
          ) : (
            banners.map((b) => {
              const bannerId = b._id || b.id;
              const isCurrentlyEditing = editingId === bannerId;
              const bannerImg = resolveImageUrl(b.imageUrl || b.image || '');

              return (
                <div
                  key={bannerId}
                  className="ocean-banner-gradient"
                  style={{
                    padding: '20px 22px',
                    display: 'flex',
                    flexDirection: 'column',
                    gap: '14px',
                    outline: isCurrentlyEditing ? '3px solid #FACC15' : 'none',
                  }}
                >
                  {bannerImg && (
                    <img
                      src={bannerImg}
                      alt={b.title}
                      onError={(e) => {
                        console.warn('Banner image failed to load:', bannerImg);
                        e.currentTarget.style.display = 'none';
                      }}
                      style={{
                        width: '100%',
                        height: '135px',
                        objectFit: 'cover',
                        borderRadius: '10px',
                        border: '1px solid rgba(255,255,255,0.25)',
                      }}
                    />
                  )}

                  <div
                    style={{
                      display: 'flex',
                      justifyContent: 'space-between',
                      alignItems: 'flex-start',
                      gap: '12px',
                    }}
                  >
                    <div style={{ flex: 1, minWidth: 0 }}>
                      <div style={{ display: 'flex', flexWrap: 'wrap', gap: '8px', alignItems: 'center' }}>
                        <span
                          style={{
                            fontSize: '0.72rem',
                            background: 'rgba(255,255,255,0.22)',
                            padding: '3px 10px',
                            borderRadius: '999px',
                            fontWeight: 600,
                          }}
                        >
                          <Sparkles size={12} style={{ verticalAlign: 'middle', marginRight: '4px' }} />
                          Active App Banner
                        </span>

                        {b.discountText && (
                          <span
                            style={{
                              fontSize: '0.74rem',
                              background: '#FACC15',
                              color: '#0F172A',
                              padding: '3px 10px',
                              borderRadius: '999px',
                              fontWeight: 700,
                              display: 'inline-flex',
                              alignItems: 'center',
                              gap: '4px',
                            }}
                          >
                            <Tag size={11} />
                            {b.discountText}
                          </span>
                        )}
                      </div>

                      <h3
                        style={{
                          fontSize: 'clamp(1.1rem, 2vw, 1.32rem)',
                          fontWeight: 700,
                          marginTop: '10px',
                          wordBreak: 'break-word',
                        }}
                      >
                        {b.title}
                      </h3>
                      <p
                        style={{
                          fontSize: '0.88rem',
                          opacity: 0.92,
                          marginTop: '4px',
                          marginBottom: '12px',
                          wordBreak: 'break-word',
                        }}
                      >
                        {b.subtitle}
                      </p>
                      <span
                        className="btn-ocean-gold"
                        style={{ padding: '6px 14px', fontSize: '0.78rem', display: 'inline-block' }}
                      >
                        {b.badge || b.buttonText || 'Shop Now →'}
                      </span>
                    </div>

                    {/* Action Buttons: Edit & Delete */}
                    <div style={{ display: 'flex', flexDirection: 'column', gap: '8px', flexShrink: 0 }}>
                      <button
                        type="button"
                        title="Edit Banner"
                        onClick={() => handleStartEdit(b)}
                        style={{
                          background: 'rgba(255,255,255,0.22)',
                          border: 'none',
                          color: '#FFF',
                          padding: '10px',
                          borderRadius: '10px',
                          cursor: 'pointer',
                        }}
                      >
                        <Pencil size={17} />
                      </button>

                      <button
                        type="button"
                        title="Delete Banner"
                        onClick={() => handleDelete(bannerId)}
                        style={{
                          background: 'rgba(239,68,68,0.35)',
                          border: 'none',
                          color: '#FFF',
                          padding: '10px',
                          borderRadius: '10px',
                          cursor: 'pointer',
                        }}
                      >
                        <Trash2 size={17} />
                      </button>
                    </div>
                  </div>
                </div>
              );
            })
          )}
        </div>
      </div>
    </div>
  );
};

export default Banners;