import axiosClient from './axiosClient';

const userApi = {
    getAll: () => axiosClient.get('/users'),
    toggleStatus: (id) => axiosClient.put(`/users/${id}/status`),
};

export default userApi;