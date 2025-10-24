const mongoose = require('mongoose');
const Joi = require('joi');

const bookingSchema = new mongoose.Schema({
  ticket_id: {
    type: mongoose.Schema.Types.ObjectId,
    ref: 'Ticket'
  },
  snackticket_id: {
    type: mongoose.Schema.Types.ObjectId,
    ref: 'SnackTicket'
  },
  user: {
    type: mongoose.Schema.Types.ObjectId,
    ref: 'User',
    required: true
  },
  total_price: {
    type: Number,
   required: true
  }
}, {
  timestamps: true
});

const Booking = mongoose.model('Booking', bookingSchema);

function validateCreateBooking(obj) {
    const schema = Joi.object({
        ticket_id: Joi.string().optional(),
        snackticket_id: Joi.string().optional(),
        user: Joi.string().required(),
        total_price: Joi.number()
    });

    return schema.validate(obj);
}

function validateUpdateBooking(obj) {
    const schema = Joi.object({
        ticket_id: Joi.string().optional(),
        snackticket_id: Joi.string().optional(),
        user: Joi.string(),
        total_price: Joi.number()
    });

    return schema.validate(obj);
}

module.exports = {
   Booking,
   validateCreateBooking,
   validateUpdateBooking
};
