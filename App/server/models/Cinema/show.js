const Joi = require('joi');
const mongoose = require('mongoose');

const showSchema = new mongoose.Schema({
  film_id: {
    type: mongoose.Schema.Types.ObjectId,
    ref: 'film',
    required: true
  },
  branches: [{
    branch_id: {
      type: mongoose.Schema.Types.ObjectId,
      ref: 'Branch',
      required: true
    },
    room_number: {
      type: String,
      required: true
    }
  }],
  show_time: {
    type: Date,
    required: true
  },

  price: {
    type: Number,
    required: true
  },
  
}, {
  timestamps: true
});

const Show = mongoose.model('Show', showSchema);


function validateCreateShow(obj) {
    const schema = Joi.object({
        film_id: Joi.string().required(),
        branches: Joi.array().items(Joi.object({
            branch_id: Joi.string().required(),
            room_number: Joi.string().required()
        })).required(),
        show_time: Joi.date().required(),
        price: Joi.number().required(),
    });

    return schema.validate(obj);
}

function validateUpdateShow(obj) {
    const schema = Joi.object({
        film_id: Joi.string(),
        branches: Joi.array().items(Joi.object({
            branch_id: Joi.string(),
            room_number: Joi.string()
        })),
        show_time: Joi.date(),
        price: Joi.number()
    });

    return schema.validate(obj);
}

module.exports = {
  Show,
  validateCreateShow,
  validateUpdateShow
};
