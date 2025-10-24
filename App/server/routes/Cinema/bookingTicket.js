const mongoose = require('mongoose');
const express = require('express');
const router = express.Router();

const Film = require("../../models/Cinema/films.js");
const { Show } = require("../../models/Cinema/show.js");
const { Snack } = require("../../models/Cinema/snack.js");

const { Ticket } = require("../../models/Cinema/ticket.js");
const { SnackTicket } = require("../../models/Cinema/ticketSnack.js");

const { Booking, validateCreateBooking } = require("../../models/Cinema/bookingTicket.js");
const { Card, validateCreateCard, validateUpdateCard } = require("../../models/User/card.js");


router.post('/', async (req, res) => {
    const { error } = validateCreateBooking(req.body);
    if (error) return res.status(400).send(error.details[0].message);

    const { ticket_id, snackticket_id, user } = req.body;

    if (!ticket_id && !snackticket_id) {
        return res.status(400).send('Either ticket_id or snackticket_id must be provided.');
    }

    try {
        let total_price = 0;

        // Fetch ticket price if ticket_id is provided
        if (ticket_id) {
            const ticket = await Ticket.findById(ticket_id);
            if (!ticket) return res.status(404).send('Ticket not found.');
            total_price += ticket.price; // Assuming `price` is a field in Ticket schema
        }

        // Fetch snack ticket price if snackticket_id is provided
        if (snackticket_id) {
            const snackTicket = await SnackTicket.findById(snackticket_id);
            if (!snackTicket) return res.status(404).send('SnackTicket not found.');
            total_price += snackTicket.total_price; // Assuming `price` is a field in SnackTicket schema
        }

        const booking = new Booking({
            ticket_id: ticket_id || null,
            snackticket_id: snackticket_id || null,
            user,
            total_price
        });

        await booking.save();
        res.send(booking);
    } catch (err) {
        res.status(500).send(err.message);
    }
});



// Route to get booking information along with user information
router.get('/', async (req, res) => {
    try {
        const bookings = await Booking.find()
            .populate({
                path: 'ticket_id',
                populate: {
                    path: 'show_id',
                    populate: {
                        path: 'film_id'
                    }
                }
            })
            .populate({
                path: 'snackticket_id',
                populate: {
                    path: 'sizeQuantities.snack_id'
                }
            })
            .populate('user');

        res.send(bookings);
    } catch (err) {
        res.status(500).send(err.message);
    }
});



router.get('/getForUser/:user_id', async (req, res) => {
    const user_id = req.params.user_id;  // Ensure you're capturing this correctly

    console.log("Querying for user ID:", user_id); // Debug output

    try {
        const bookings = await Booking.find({ user: user_id })  // Adjusted to correct reference
            .populate({
                path: 'ticket_id',
                populate: {
                    path: 'show_id',
                    populate: {
                        path: 'film_id'
                    }
                }
            })
            .populate({
                path: 'snackticket_id',
                populate: {
                    path: 'sizeQuantities.snack_id'
                }
            })
            .populate('user');

        if (bookings.length === 0) {
            res.status(404).send('No bookings found for this user.');
        } else {
            res.json(bookings);
        }
    } catch (err) {
        console.error('Failed to retrieve bookings:', err);
        res.status(500).send('Server error: ' + err.message);
    }
});


// DELETE a complete booking with refund
router.delete('/complete/:bookingId', async (req, res) => {
    const { bookingId } = req.params;
  
    try {
      const booking = await Booking.findById(bookingId).populate('ticket_id').populate('snackticket_id');
      if (!booking) {
        return res.status(404).send('Booking not found');
      }
  
      let totalRefund = 0;
  
      // Delete the ticket if exists and add to refund total
      if (booking.ticket_id) {
        const ticket = await Ticket.findById(booking.ticket_id._id);
        if (ticket) {
          totalRefund += ticket.price;
          await Ticket.findByIdAndDelete(ticket._id);
        }
      }
  
      // Delete the snack ticket if exists and add to refund total
      if (booking.snackticket_id) {
        const snackTicket = await SnackTicket.findById(booking.snackticket_id._id);
        if (snackTicket) {
          totalRefund += snackTicket.total_price;
          await SnackTicket.findByIdAndDelete(snackTicket._id);
        }
      }
  
      // Refund the total amount to the user's card
      const card = await Card.findOne({ user_id: booking.user });
      if (!card) {
        return res.status(404).send('User card not found.');
      }
  
      card.balance += totalRefund;  // Add the refund to the balance
      await card.save();
  
      // Finally, delete the booking
      await Booking.findByIdAndDelete(bookingId);
      
      res.send({ message: 'Complete booking deleted successfully', refundAmount: totalRefund });
    } catch (error) {
      res.status(500).send('Server error: ' + error.message);
    }
  });
 // DELETE a snack ticket from a booking and adjust the total price
router.delete('/complete/:bookingId/snack', async (req, res) => {
    const { bookingId } = req.params;
  
    try {
      const booking = await Booking.findById(bookingId).populate('snackticket_id');
      if (!booking) {
        return res.status(404).send('Booking not found');
      }
  
      // If no snack ticket, return an error
      if (!booking.snackticket_id) {
        return res.status(404).send('No snack ticket associated with this booking');
      }
  
      const snackTicket = await SnackTicket.findById(booking.snackticket_id._id);
      if (!snackTicket) {
        return res.status(404).send('Snack ticket not found');
      }
  
      // Refund the total snack price to the user's card
      const card = await Card.findOne({ user_id: booking.user });
      if (!card) {
        return res.status(404).send('User card not found');
      }
  
      card.balance += snackTicket.total_price;  // Add the snack ticket price to the balance
      await card.save();
  
      // Delete the snack ticket
      await SnackTicket.findByIdAndDelete(snackTicket._id);
  
      // Adjust the total price in the booking
      booking.total_price -= snackTicket.total_price;
      if (booking.total_price < 0) { // Ensure the total price does not go negative
        booking.total_price = 0;
      }
      await booking.save();
  
      // Update the booking to remove the snack ticket reference
      booking.snackticket_id = null;
  
      res.send({ message: 'Snack ticket deleted successfully and booking updated', refundAmount: snackTicket.total_price, newTotalPrice: booking.total_price });
    } catch (error) {
      res.status(500).send('Server error: ' + error.message);
    }
  });
  

module.exports = router;
