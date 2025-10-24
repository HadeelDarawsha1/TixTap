
const mongoose = require('mongoose');
const Joi = require('joi');


const seatSchema = new mongoose.Schema({
  seatNumber: { type: String, required: true },
  isBooked: { type: Boolean, default: false }
});

const ticketSchema = new mongoose.Schema({
  user_id: {
    type: mongoose.Schema.Types.ObjectId,
    ref: 'User',
    required: true
  },
  show_id: {
    type: mongoose.Schema.Types.ObjectId,
    ref: 'Show',
    required: true
  },
  branch_id: {
    type: String,
   // ref: 'Branch',
    required: true
  },
  seat_numbers: [seatSchema],

  price: {
    type: Number,
    required: true
  },
  discountDescription: {  // Field for the discount description
    type: String,
    required: true
  }
}, {
  timestamps: true
});

const Ticket = mongoose.model('Ticket', ticketSchema);





function validateCreateTicket(obj) {
  const schema = Joi.object({
      user_id: Joi.string().required(),
      show_id: Joi.string().required(),
      branch_id: Joi.string().required(),
      seat_numbers: Joi.array().items(Joi.object({
          seatNumber: Joi.string().required(),
          isBooked: Joi.boolean()
      })).required(),
      price: Joi.number().required(),
      discountDescription: Joi.string().required()
  });

  return schema.validate(obj);
}




function validateUpdateTicket(obj) {
  const schema = Joi.object({
    //branch_id: Joi.string().required(),
    seat_numbers: Joi.array().items(Joi.object({
      seatNumber: Joi.string().required(),
      isBooked: Joi.boolean()
  })).required(),
  });

  return schema.validate(obj);
}



module.exports={
   Ticket,
   validateCreateTicket,
   validateUpdateTicket 
};