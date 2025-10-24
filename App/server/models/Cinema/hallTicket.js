
const mongoose = require('mongoose');
const Joi = require('joi');


const hallTicketSchema = new mongoose.Schema({
    hall_id: {
      type: mongoose.Schema.Types.ObjectId,
      ref: 'Hall',
      required: true
    },
    price: {
      type:Number,
      required: true
    },
    discountDescription: { 
      type: String,
      required: true
    }
  }, {
    timestamps: true
  });
  
  const hallTicket = mongoose.model('hallTicket', hallTicketSchema);


  function validateCreateHallTicket(obj) {
    const schema = Joi.object({
        hall_id: Joi.string().required(),
        price: Joi.number().required(),
        discountDescription: Joi.string().required()
    });
  
    return schema.validate(obj);
  }


  module.exports={
    hallTicket,
    validateCreateHallTicket
 };