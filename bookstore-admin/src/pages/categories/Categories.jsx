import React, { useState, useEffect } from 'react';
import { Plus, Trash2 } from 'lucide-react';
import categoryApi from '../../api/categoryApi'; // Backend categories API

const Categories = () => {
  const [categories, setCategories] = useState([]);
  const [newName, setNewName] = useState('');
  const [newColor, setNewColor] = useState('#0EA5E9');
  const [loading, setLoading] = useState(false);
  const [error, setError] = useState(null);

  useEffect(() => {
    fetchCategories();
  }, []);

  const fetchCategories = async () => {
    try {
      setLoading(true);
      setError(null);
      const res = await categoryApi.getAll();

      console.log("RAW API Response:", res);

      // Safe extraction: Axios response ke mutabiq data nikalna
      let responseData = res.data !== undefined ? res.data : res;

      let rawList = [];
      if (Array.isArray(responseData)) {
        rawList = responseData;
      } else if (responseData && typeof responseData === 'object') {
        rawList = responseData.data || responseData.categories || responseData.result || [];
      }

      console.log("Extracted Categories List:", rawList);
      setCategories(Array.isArray(rawList) ? rawList : []);
    } catch (err) {
      console.error(err);
      setError('Categories load karne mein masla ho gaya.');
    } finally {
      setLoading(false);
    }
  };

  const addCategory = async (e) => {
    e.preventDefault();
    if (!newName.trim()) return;

    try {
      setError(null);
      const newCat = { name: newName, color: newColor };
      const res = await categoryApi.create(newCat);
      const savedCategory = res.data?.category || res.data || res;

      setCategories((prev) => [...(Array.isArray(prev) ? prev : []), savedCategory]);
      setNewName('');
      setNewColor('#0EA5E9');
    } catch (err) {
      alert('Category add karte waqt error aa gaya.');
    }
  };

  const handleDelete = async (id) => {
    if (window.confirm('Kya aap waqai is category ko delete karna chahte hain?')) {
      try {
        await categoryApi.remove(id);
        setCategories((prev) => (Array.isArray(prev) ? prev.filter((c) => (c._id || c.id) !== id) : []));
      } catch (err) {
        alert('Category delete karte waqt error aa gaya.');
      }
    }
  };

  const safeCategories = Array.isArray(categories) ? categories : [];

  return (
    <div>
      <div className="page-header">
        <div>
          <h1 className="page-title">Book Categories</h1>
          <p className="page-subtitle">Manage genres and badge colors shown on the app home screen</p>
        </div>
      </div>

      {error && (
        <div style={{ marginBottom: '16px', padding: '12px', background: '#fee2e2', color: '#b91c1c', borderRadius: '8px' }}>
          {error}
        </div>
      )}

      <div style={{ display: 'grid', gridTemplateColumns: 'repeat(auto-fit, minmax(300px, 1fr))', gap: '20px' }}>
        {/* Add New Category Form */}
        <form onSubmit={addCategory} className="ocean-card">
          <h3 style={{ fontSize: '1.05rem', marginBottom: '16px' }}>Add New Genre</h3>
          <div style={{ marginBottom: '14px' }}>
            <label style={{ display: 'block', fontSize: '0.82rem', marginBottom: '6px' }}>Category Name</label>
            <input
              className="ocean-input"
              placeholder="e.g., History, Biography"
              value={newName}
              onChange={(e) => setNewName(e.target.value)}
              required
            />
          </div>
          <div style={{ marginBottom: '18px' }}>
            <label style={{ display: 'block', fontSize: '0.82rem', marginBottom: '6px' }}>Badge Hex Color</label>
            <input
              type="color"
              value={newColor}
              onChange={(e) => setNewColor(e.target.value)}
              style={{ width: '100%', height: '42px', border: 'none', borderRadius: '8px', cursor: 'pointer' }}
            />
          </div>
          <button type="submit" className="btn-ocean-primary" style={{ width: '100%' }}>
            <Plus size={17} /> Add Category
          </button>
        </form>

        {/* Active Categories List from Database */}
        <div className="ocean-card">
          <h3 style={{ fontSize: '1.05rem', marginBottom: '16px' }}>Active Categories</h3>

          {loading ? (
            <p style={{ textAlign: 'center', padding: '20px', color: 'var(--text-secondary)' }}>Loading categories...</p>
          ) : safeCategories.length === 0 ? (
            <p style={{ textAlign: 'center', padding: '20px', color: 'var(--text-secondary)' }}>Abhi tak koi category mojood nahi hai.</p>
          ) : (
            <div style={{ display: 'flex', flexDirection: 'column', gap: '12px' }}>
              {safeCategories.map((cat, idx) => {
                const catId = cat?._id || cat?.id || idx;

                // Book count ki mukhtalif keys check ki ja rahi hain
                const bookCount = cat?.booksCount ?? cat?.count ?? cat?.bookCount ?? cat?.totalBooks ?? 0;

                return (
                  <div
                    key={catId}
                    style={{
                      display: 'flex',
                      justifyContent: 'space-between',
                      alignItems: 'center',
                      padding: '12px 16px',
                      borderRadius: '12px',
                      backgroundColor: 'var(--bg-input)',
                      border: '1px solid var(--border-color)',
                    }}
                  >
                    <div style={{ display: 'flex', alignItems: 'center', gap: '12px' }}>
                      <span style={{ width: '16px', height: '16px', borderRadius: '50%', backgroundColor: cat?.color || '#0EA5E9' }} />
                      <div>
                        <div style={{ fontWeight: 600, fontSize: '0.92rem' }}>{cat?.name || 'Unnamed'}</div>
                        <div style={{ fontSize: '0.76rem', color: 'var(--text-secondary)' }}>{bookCount} Books</div>
                      </div>
                    </div>
                    <button
                      type="button"
                      onClick={() => handleDelete(cat?._id || cat?.id)}
                      style={{ background: 'none', border: 'none', color: '#EF4444', cursor: 'pointer' }}
                    >
                      <Trash2 size={17} />
                    </button>
                  </div>
                );
              })}
            </div>
          )}
        </div>
      </div>
    </div>
  );
};

export default Categories;