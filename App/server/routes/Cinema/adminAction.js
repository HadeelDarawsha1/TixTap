const express = require("express");
const router = express.Router();
const asyncHandler = require("express-async-handler");
const Joi = require('joi');
const { adminAction } = require("../../models/Cinema/adminAction");

// مسار لجلب الأنشطة
router.get('/', async (req, res) => {
    try {
        const actions = await adminAction.find().populate('adminId');
        res.json(actions);
    } catch (err) {
        res.status(500).json({ message: err.message });
    }
});

// مسار لحفظ الأنشطة
router.post('/', async (req, res) => {
    // التحقق من البيانات باستخدام Joi
    const schema = Joi.object({
        adminId: Joi.string().required(),
        action: Joi.string().required()
    });

    const { error } = schema.validate(req.body);
    if (error) return res.status(400).send(error.details[0].message);

    try {
        const newAction = new adminAction({
            adminId: req.body.adminId,
            action: req.body.action,
            timestamp: Date.now()  // تعيين الطابع الزمني إلى الوقت الحالي
        });

        const savedAction = await newAction.save();
        res.status(201).json(savedAction);
    } catch (err) {
        res.status(500).json({ message: err.message });
    }
});

module.exports = router;
