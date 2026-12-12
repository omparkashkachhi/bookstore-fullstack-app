const express = require('express');
const router = express.Router();
const Banner = require('../models/Banner');

// @route   GET /api/banners
router.get('/', async (req, res) => {
    try {
        res.set('Cache-Control', 'no-store');
        const banners = await Banner.find({}).sort({ createdAt: -1 });
        res.status(200).json({
            success: true,
            count: banners.length,
            banners,
            data: banners,
        });
    } catch (error) {
        res.status(500).json({ success: false, message: error.message });
    }
});

// @route   POST /api/banners
router.post('/', async (req, res) => {
    try {
        const { title, subtitle, discountText, badge, buttonText, genre, active, isActive } = req.body;

        if (!title || !title.trim()) {
            return res.status(400).json({ success: false, message: 'Banner title is required' });
        }

        const btnLabel = (badge || buttonText || 'Shop Now →').trim();
        const activeState = active !== undefined ? active : isActive !== undefined ? isActive : true;

        const banner = await Banner.create({
            title: title.trim(),
            subtitle: subtitle ? subtitle.trim() : '',
            discountText: discountText ? discountText.trim() : '',
            badge: btnLabel,
            buttonText: btnLabel,
            genre: genre ? genre.trim() : '',
            active: activeState,
            isActive: activeState,
        });

        res.status(201).json({
            success: true,
            banner,
            data: banner,
        });
    } catch (error) {
        res.status(500).json({ success: false, message: error.message });
    }
});

// @route   PUT /api/banners/:id
router.put('/:id', async (req, res) => {
    try {
        const { title, subtitle, discountText, badge, buttonText, genre, active, isActive } = req.body;

        if (!title || !title.trim()) {
            return res.status(400).json({ success: false, message: 'Banner title is required' });
        }

        const btnLabel = (badge || buttonText || 'Shop Now →').trim();
        const activeState = active !== undefined ? active : isActive !== undefined ? isActive : true;

        const updatedBanner = await Banner.findByIdAndUpdate(
            req.params.id,
            {
                title: title.trim(),
                subtitle: subtitle ? subtitle.trim() : '',
                discountText: discountText ? discountText.trim() : '',
                badge: btnLabel,
                buttonText: btnLabel,
                genre: genre ? genre.trim() : '',
                active: activeState,
                isActive: activeState,
            },
            { new: true, runValidators: true }
        );

        if (!updatedBanner) {
            return res.status(404).json({ success: false, message: 'Banner not found' });
        }

        res.status(200).json({
            success: true,
            banner: updatedBanner,
            data: updatedBanner,
        });
    } catch (error) {
        res.status(500).json({ success: false, message: error.message });
    }
});

// @route   DELETE /api/banners/:id
router.delete('/:id', async (req, res) => {
    try {
        const deleted = await Banner.findByIdAndDelete(req.params.id);
        if (!deleted) {
            return res.status(404).json({ success: false, message: 'Banner not found' });
        }
        res.status(200).json({ success: true, message: 'Banner deleted successfully' });
    } catch (error) {
        res.status(500).json({ success: false, message: error.message });
    }
});

module.exports = router;