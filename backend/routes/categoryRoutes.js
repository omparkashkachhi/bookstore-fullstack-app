const express = require('express');
const router = express.Router();
const Category = require('../models/Category');
const Book = require('../models/Book');

// 1. Get All Categories with Real Book Count
const getCategories = async (req, res) => {
    try {
        const categories = await Category.find().lean();
        const allBooks = await Book.find().lean();

        const categoriesWithCount = categories.map((cat) => {
            const catName = String(cat.name || '').trim().toLowerCase();
            const catId = String(cat._id || '').trim();

            const matchedCount = allBooks.filter((book) => {
                const rawCat = book.category || book.genre || book.cat || book.categoryId || '';

                if (Array.isArray(rawCat)) {
                    return rawCat.some(item => {
                        const val = String(item?._id || item?.name || item || '').trim().toLowerCase();
                        return val === catName || val === catId;
                    });
                }

                if (typeof rawCat === 'object' && rawCat !== null) {
                    const objId = String(rawCat._id || '').trim();
                    const objName = String(rawCat.name || '').trim().toLowerCase();
                    return objId === catId || objName === catName;
                }

                const bookCat = String(rawCat).trim().toLowerCase();
                return (bookCat && bookCat === catName) || (bookCat && bookCat === catId);
            }).length;

            return {
                ...cat,
                booksCount: matchedCount,
                count: matchedCount
            };
        });

        res.status(200).json({
            success: true,
            count: categoriesWithCount.length,
            categories: categoriesWithCount,
            data: categoriesWithCount
        });
    } catch (error) {
        console.error('Error fetching categories:', error);
        res.status(500).json({
            success: false,
            message: 'Server error while fetching categories',
            error: error.message
        });
    }
};

// 2. Create New Category
const createCategory = async (req, res) => {
    try {
        const { name, color } = req.body;
        if (!name || !name.trim()) {
            return res.status(400).json({ success: false, message: 'Category name is required' });
        }

        const category = await Category.create({
            name: name.trim(),
            color: color || '#0EA5E9'
        });

        res.status(201).json({
            success: true,
            category: { ...category.toObject(), booksCount: 0 },
            data: { ...category.toObject(), booksCount: 0 }
        });
    } catch (error) {
        res.status(500).json({ success: false, message: error.message });
    }
};

// 3. Delete Category
const deleteCategory = async (req, res) => {
    try {
        const category = await Category.findByIdAndDelete(req.params.id);
        if (!category) {
            return res.status(404).json({ success: false, message: 'Category not found' });
        }
        res.status(200).json({ success: true, message: 'Category deleted' });
    } catch (error) {
        res.status(500).json({ success: false, message: error.message });
    }
};

// Routes
router.get('/', getCategories);
router.post('/', createCategory);
router.delete('/:id', deleteCategory);

// Export router for server.js + functions for any controller imports
router.getCategories = getCategories;
router.createCategory = createCategory;
router.deleteCategory = deleteCategory;

module.exports = router;