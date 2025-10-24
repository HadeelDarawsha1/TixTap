const mongoose = require('mongoose');
const Joi = require('joi');

const adminActionSchema = new mongoose.Schema({
    adminId: {
        type: mongoose.Schema.Types.ObjectId,
        ref: 'User',  // يجب أن يكون مطابقًا لاسم نموذج المستخدم لديك
        required: true
    },
    action: {
        type: String,
        required: true
    },
    timestamp: {
        type: Date,
        default: Date.now,  // تعيين القيمة الافتراضية إلى الوقت الحالي
        required: true
    }
});

const adminAction = mongoose.model("adminAction", adminActionSchema);

module.exports = {
    adminAction
};
