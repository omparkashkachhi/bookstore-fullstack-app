import axiosClient from './axiosClient';

const bookApi = {
  // Public ya general list ke liye
  getAll: (params) => axiosClient.get('/books', { params }),
  getById: (id) => axiosClient.get(`/books/${id}`),

  // Admin routes ke liye /admin/books use karein
  create: (data) => axiosClient.post('/admin/books', data),
  update: (id, data) => axiosClient.put(`/admin/books/${id}`, data),
  remove: (id) => axiosClient.delete(`/admin/books/${id}`),
};

export default bookApi;