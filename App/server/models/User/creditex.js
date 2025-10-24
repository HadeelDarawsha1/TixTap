const mongoose = require('mongoose');
const Joi = require('joi');

const creditexSchema = new mongoose.Schema({
  user_id: {
    type: mongoose.Schema.Types.ObjectId,
    ref: 'User',
    required: true
  },
  amount: {
    type: Number,
    required: true,
    default: 0
  },
  

}, {
  timestamps: true
});

const Creditex= mongoose.model('Creditex',creditexSchema);

function validateCreateCreditex(obj) {
    const schema = Joi.object({
        user_id: Joi.string().required(),
        amount: Joi.number().min(0).default(0) // Validation to ensure a non-negative number
    });
  
    return schema.validate(obj);
}

function validateUpdateCreditex(obj) {
    const schema = Joi.object({
        amount: Joi.number().greater(0).required() // Ensure the amount is greater than 0
    });
  
    return schema.validate(obj);
}


module.exports = {
   Creditex,
   validateCreateCreditex,
   validateUpdateCreditex
};
