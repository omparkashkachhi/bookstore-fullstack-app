import React, { useState } from 'react';
import { Search, ChevronLeft, ChevronRight } from 'lucide-react';

const DataTable = ({ columns, data = [], searchPlaceholder = 'Search records...', pageSize = 5 }) => {
  const [query, setQuery] = useState('');
  const [page, setPage] = useState(1);

  // Safety check: Agar data array nahi hai toh empty array use ho ga taake crash na ho
  const safeData = Array.isArray(data) ? data : [];

  const filtered = safeData.filter((row) =>
    Object.values(row || {}).some((val) =>
      String(val || '').toLowerCase().includes(query.toLowerCase())
    )
  );

  const totalPages = Math.max(1, Math.ceil(filtered.length / pageSize));
  const paginated = filtered.slice((page - 1) * pageSize, page * pageSize);

  return (
    <div className="ocean-card">
      <div style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'center', marginBottom: '18px', gap: '12px', flexWrap: 'wrap' }}>
        <div style={{ position: 'relative', width: '300px' }}>
          <Search size={16} style={{ position: 'absolute', left: '13px', top: '50%', transform: 'translateY(-50%)', color: 'var(--text-muted)' }} />
          <input
            type="text"
            className="ocean-input"
            style={{ paddingLeft: '38px' }}
            placeholder={searchPlaceholder}
            value={query}
            onChange={(e) => {
              setQuery(e.target.value);
              setPage(1);
            }}
          />
        </div>
        <span style={{ fontSize: '0.82rem', color: 'var(--text-secondary)' }}>
          Showing {paginated.length} of {filtered.length} entries
        </span>
      </div>

      <div className="ocean-table-wrapper">
        <table className="ocean-table">
          <thead>
            <tr>
              {columns.map((col) => (
                <th key={col.key}>{col.label}</th>
              ))}
            </tr>
          </thead>
          <tbody>
            {paginated.length === 0 ? (
              <tr>
                <td colSpan={columns.length} style={{ textAlign: 'center', padding: '24px', color: 'var(--text-muted)' }}>
                  No matching records found.
                </td>
              </tr>
            ) : (
              paginated.map((row, idx) => (
                <tr key={row?.id || idx}>
                  {columns.map((col) => (
                    <td key={col.key}>
                      {col.render ? col.render(row) : row?.[col.key]}
                    </td>
                  ))}
                </tr>
              ))
            )}
          </tbody>
        </table>
      </div>

      {/* Pagination */}
      <div style={{ display: 'flex', justifyContent: 'flex-end', alignItems: 'center', gap: '10px', marginTop: '18px' }}>
        <button
          className="btn-ocean-secondary"
          disabled={page === 1}
          onClick={() => setPage((p) => Math.max(1, p - 1))}
          style={{ padding: '6px 12px' }}
        >
          <ChevronLeft size={16} /> Prev
        </button>
        <span style={{ fontSize: '0.84rem', fontWeight: 600 }}>
          Page {page} of {totalPages}
        </span>
        <button
          className="btn-ocean-secondary"
          disabled={page === totalPages}
          onClick={() => setPage((p) => Math.min(totalPages, p + 1))}
          style={{ padding: '6px 12px' }}
        >
          Next <ChevronRight size={16} />
        </button>
      </div>
    </div>
  );
};

export default DataTable;