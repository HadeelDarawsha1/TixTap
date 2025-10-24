const mongoose = require('mongoose');
const Joi = require('joi');

const hallSchema = new mongoose.Schema({
    user_id: {
      type: mongoose.Schema.Types.ObjectId,
      ref: 'User',
      required: true
    },
    type: {
      type: String,
      required: true,
      enum: ['specific movie', 'personal event'], // Add more types as needed
    },
    title: {
      type: String,
      required: true
    },
    description: { 
      type: String,
      required: true
    },
    response: {
      type: Boolean,
      default: false
    },
    booked: { // New field to indicate if the booking is confirmed
      type: Boolean,
      default: false
    },
    pricingDetails: [{
      price: {
        type: Number,
        required: function() { return this.response; } // Required if response is true
      },
      discountDescription: {
        type: String,
        required: function() { return this.response; } // Required if response is true
      }
    }]
  }, {
    timestamps: true
  });

const Hall = mongoose.model('Hall', hallSchema);

function validateCreateHall(obj) {
  const schema = Joi.object({
      user_id: Joi.string().required(),
      type: Joi.string().required().valid('specific movie', 'personal event'),
      title: Joi.string().required(),
      description: Joi.string().required(),
      response: Joi.boolean(),
      booked: Joi.boolean(),
      pricingDetails: Joi.when('response', {
        is: true,
        then: Joi.array().items(Joi.object({
          price: Joi.number().required(),
          discountDescription: Joi.string().required()
        })),
        otherwise: Joi.array().empty()
      })
  });

  return schema.validate(obj);
}

module.exports = {
  Hall,
  validateCreateHall
};
