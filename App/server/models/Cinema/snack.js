const Joi = require('joi');
const mongoose = require('mongoose');

const sizeSchema = new mongoose.Schema({
  size: {
    type: String,
    enum: ['S', 'M', 'L'],
    required: true
  },
  quantity: {
    type: Number,
    required: true
  },
  price: {
    type: Number,
    required: true
  }
});

const snackSchema = new mongoose.Schema({
  snack_name: {
    type: String,
    required: true
  },
  branch_id: {
    type: mongoose.Schema.Types.ObjectId,
    ref: 'Branch',
    required: true
  },
  sizes: [sizeSchema], // Uses the sizeSchema for multiple sizes
  photo: {
    type: String,
    default: "logosnack.jpg",
  },
  description: {
    type: String,
    required: true
  }
}, {
  timestamps: true
});

const Snack = mongoose.model('Snack', snackSchema);

const sizeValidationSchema = Joi.object({
  size: Joi.string().valid('S', 'M', 'L').required(),
  quantity: Joi.number().required(),
  price: Joi.number().required()
});

function validateCreateSnack(obj) {
  const schema = Joi.object({
    snack_name: Joi.string().required(),
    branch_id: Joi.string().required(),
    sizes: Joi.array().items(sizeValidationSchema).required(),
    photo: Joi.string(),
    description: Joi.string().required()      
  });
  return schema.validate(obj);
}

function validateUpdateSnack(obj) {
  const schema = Joi.object({
    snack_name: Joi.string(),
    branch_id: Joi.string(),
    sizes: Joi.array().items(sizeValidationSchema),
    photo: Joi.string(),
    description: Joi.string()     
  });
  return schema.validate(obj);
}

module.exports = {
  Snack,
  validateCreateSnack,
  validateUpdateSnack
};
