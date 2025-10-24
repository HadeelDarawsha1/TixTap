const Joi = require('joi');
const mongoose = require('mongoose');

// Define a sub-schema for snack, size, and quantity
const sizeDetailSchema = new mongoose.Schema({
  size: {
    type: String,
    enum: ['S', 'M', 'L'],
    required: true
  },
  quantity: {
    type: Number,
    required: true,
    min: 1
  }
});

const sizeQuantitySchema = new mongoose.Schema({
  snack_id: {
    type: mongoose.Schema.Types.ObjectId,
    ref: 'Snack',
    required: true
  },
  sizes: [sizeDetailSchema], // Now 'sizes' is an array of sizeDetail
});

const snackTicketSchema = new mongoose.Schema({
  user_id: {
    type: mongoose.Schema.Types.ObjectId,
    ref: 'User',
    required: true
  },
  sizeQuantities: [sizeQuantitySchema], // Holds multiple snacks with their sizes and quantities
  total_price: {
    type: Number,
    required: true
  },
  discountDescription: {
    type: String,
    default: ""
  }
}, {
  timestamps: true
});

const SnackTicket = mongoose.model('SnackTicket', snackTicketSchema);

function validateCreateSnackTicket(snackTicketData) {
  const schema = Joi.object({
      user_id: Joi.string().required(),
      sizeQuantities: Joi.array().items(Joi.object({
          snack_id: Joi.string().required(),
          sizes: Joi.array().items(Joi.object({
              size: Joi.string().valid('S', 'M', 'L').required(),
              quantity: Joi.number().min(1).required()
          })).required(),
      })).required(),
      total_price: Joi.number().required(),
      discountDescription: Joi.string()
  });

  return schema.validate(snackTicketData);
}

module.exports = {
  SnackTicket,
  validateCreateSnackTicket
};
