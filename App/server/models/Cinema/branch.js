const mongoose = require('mongoose');
const Joi = require('joi');

const branchSchema = new mongoose.Schema({
  name: {
    type: String,
    required: true,
    trim: true,
    maxlength: 20,
  },
  address: {
    type: String,
    required: true,
    trim: true,
    maxlength: 20,
  },
  phoneNumber: {
    type: String,
    required: true,
    validate: {
      validator: function(v) {
        return /^[0-9]{10}$/.test(v); // Validates that phoneNumber is exactly 10 digits
      },
      message: props => `${props.value} is not a valid phone number!`
    }
  },
  rooms: [{
    room_number: {
      type: Number,
      required: true
    },
    rows: {
      type: Number,
      required: true,
     // default: 5
    },
    columns: {
      type: Number,
      required: true,
      //default: 14
    },
    // Add any additional details about the room here
  }]
}, {
  timestamps: true,
});


const Branch = mongoose.model("Branch", branchSchema);

function validateCreateBranch(obj) {
  const schema = Joi.object({
    name: Joi.string().trim().max(20).required(),
    address: Joi.string().trim().max(20).required(),
    phoneNumber: Joi.string().length(10).required(),
    rooms: Joi.array().items(Joi.object({
      room_number: Joi.number().required(),
      rows: Joi.number().required(),
      columns: Joi.number().required()
    }))
  });

  return schema.validate(obj);
}

function validateUpdateBranch(obj) {
  const schema = Joi.object({
    name: Joi.string().trim().max(20),
    address: Joi.string().trim().max(20),
    phoneNumber: Joi.string().length(10),
    rooms: Joi.array().items(Joi.object({
      room_number: Joi.number(),
      rows: Joi.number(),
      columns: Joi.number(),
      _id: Joi.string().optional() // Allow '_id' as an optional field
    }))
  });

  return schema.validate(obj);
}


module.exports = {
  Branch,
  validateCreateBranch,
  validateUpdateBranch
};
