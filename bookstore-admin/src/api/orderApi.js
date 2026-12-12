import axiosClient from './axiosClient';

const orderApi = {
  // Admin ke liye saare orders fetch karne ke liye /admin/orders call karein
  getAll: (params) => axiosClient.get('/admin/orders', { params }),

  getById: (id) => axiosClient.get(`/orders/${id}`),

  // Status update ke liye PUT use karein (jaisa backend adminRoutes.js mein hai)
  updateStatus: (id, statusData) => axiosClient.put(`/admin/orders/${id}/status`, statusData),
};

export default orderApi;