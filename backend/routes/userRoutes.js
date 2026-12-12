const express = require('express');
const router = express.Router();
const User = require('../models/User');

// Get all users (Simple & Clean)
router.get('/', async (req, res) => {
    try {
        const users = await User.find({}).select('-password');
        res.json({ success: true, data: users });
    } catch (error) {
        res.status(500).json({ success: false, message: error.message });
    }
});

module.exports = router;