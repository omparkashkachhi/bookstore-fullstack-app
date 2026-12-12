const Setting = require('../models/Setting');

// Get Store Settings
const getSettings = async (req, res) => {
    try {
        let settings = await Setting.findOne();
        if (!settings) {
            // Agar pehli dafa hai toh default settings create kar do
            settings = await Setting.create({
                storeName: 'Book Store',
                deliveryFee: 5,
                taxPercent: 10,
                codEnabled: true,
                cardEnabled: true,
            });
        }
        res.json({ success: true, data: settings });
    } catch (error) {
        res.status(500).json({ success: false, message: error.message });
    }
};

// Update Store Settings
const updateSettings = async (req, res) => {
    try {
        let settings = await Setting.findOne();
        if (!settings) {
            settings = new Setting(req.body);
        } else {
            settings.storeName = req.body.storeName ?? settings.storeName;
            settings.deliveryFee = req.body.deliveryFee ?? settings.deliveryFee;
            settings.taxPercent = req.body.taxPercent ?? settings.taxPercent;
            settings.codEnabled = req.body.codEnabled ?? settings.codEnabled;
            settings.cardEnabled = req.body.cardEnabled ?? settings.cardEnabled;
        }
        const updatedSettings = await settings.save();
        res.json({ success: true, data: updatedSettings });
    } catch (error) {
        res.status(500).json({ success: false, message: error.message });
    }
};

module.exports = { getSettings, updateSettings };