import axiosClient from './axiosClient';

const settingsApi = {
    getSettings: () => axiosClient.get('/settings'),
    updateSettings: (data) => axiosClient.put('/settings', data),
};

export default settingsApi;