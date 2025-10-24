const express = require("express");
const router = express.Router();
const asyncHandler = require("express-async-handler");
const { User } = require("../../models/User/user.js");
const { Show } = require("../../models/Cinema/show.js");
const { Ticket, validateCreateTicket, validateUpdateTicket} = require("../../models/Cinema/ticket.js");
const { Card, validateCreateCard, validateUpdateCard } = require("../../models/User/card.js");
const film= require("../../models/Cinema/films.js");
const  {Branch,validateCreateBranch,validateUpdateBranch} = require("../../models/Cinema/branch.js");

const { ObjectId } = require('mongoose').Types;



  
/**
 * Update an existing ticket
 * @route PUT /tickets/:ticketId
 * @access private
 */
router.put("/:ticketId", asyncHandler(async (req, res) => {
    const ticketId = req.params.ticketId;
  
    // Validate the request body for updating a ticket
    const { error } = validateUpdateTicket(req.body);
    if (error) {
      // Handle validation error
      return res.status(400).send(error.details[0].message);
    }
  
    try {
      // Update the ticket
      const updatedTicket = await Ticket.findByIdAndUpdate(ticketId, req.body, { new: true });
  
      if (!updatedTicket) {
        return res.status(404).json({ message: "Ticket not found" });
      }
  
      res.json(updatedTicket);
    } catch (err) {
      // Handle database error
      res.status(500).json({ message: "Failed to update ticket", error: err.message });
    }
  }));


  //Cancel Ticket
  
  router.delete("/cancel/:ticketId", asyncHandler(async (req, res) => {
    const { ticketId } = req.params;
    const ticket = await Ticket.findById(ticketId);

    if (!ticket) {
        return res.status(404).send('Ticket not found.');
    }

    // Check if the cancellation is within two days of the purchase
    const purchaseDate = ticket.createdAt;
    const currentDate = new Date();
    const diffTime = Math.abs(currentDate - purchaseDate);
    const diffDays = Math.ceil(diffTime / (1000 * 60 * 60 * 24));

    if (diffDays > 2) {
        return res.status(403).send('Cancellation period exceeded. Tickets can only be cancelled within two days of purchase.');
    }

    // Refund the ticket price to the user's card
    const card = await Card.findOne({ user_id: ticket.user_id });
    if (card) {
        card.balance += ticket.price;  // Refund the ticket price
        await card.save();
    } else {
        return res.status(404).send('User card not found.');
    }

    // Delete the ticket
    await Ticket.findByIdAndDelete(ticketId);

    res.send({ message: "Ticket cancelled successfully and refund issued.", refundAmount: ticket.price });
}));

//create ticket
//create ticket
router.post("/:show_id/:user_id", asyncHandler(async (req, res) => {
    console.log("Received request: ", req.method, req.url);
    console.log("Received headers: ", req.headers);
    console.log("Received body: ", req.body);
    console.log("Params: ", req.params);

  //  console.log(req.body);  // Logging to see what is received
    const { show_id, user_id } = req.params;
    const { seat_number, branch_id } = req.body;  // Change to seat_number to match your request body

    if (!seat_number || !Array.isArray(seat_number)) {
        return res.status(400).json({ message: "seat_number must be an array" });
    }

    const show = await Show.findById(show_id);
    if (!show) {
        return res.status(404).json({ message: "Show not found" });
    }

    const card = await Card.findOne({ user_id });
    if (!card) {
        return res.status(404).send('Card not found.');
    }

    const originalPricePerSeat = show.price;
    const numberOfSeats = seat_number.length;  // Using seat_number here
    const totalOriginalPrice = originalPricePerSeat * numberOfSeats;
    const discountedPricePerSeat = originalPricePerSeat * 0.9;
    const totalDiscountedPrice = discountedPricePerSeat * numberOfSeats;
    const discountDescription = `10% discount applied: Originally $${totalOriginalPrice.toFixed(2)}, now $${totalDiscountedPrice.toFixed(2)}`;

    if (card.balance < totalDiscountedPrice) {
        return res.status(400).json({ message: "Insufficient card balance." });
    }

    const ticketData = {
        user_id,
        show_id,
        branch_id,
        seat_numbers: seat_number,  // Using seat_number as seat_numbers
        price: totalDiscountedPrice,
        discountDescription
    };

    const { error } = validateCreateTicket(ticketData);
    if (error) {
        return res.status(400).send(error.details[0].message);
    }

    const newTicket = new Ticket(ticketData);
    await newTicket.save();

    card.balance -= totalDiscountedPrice;
    await card.save();

    res.status(201).json(newTicket);  // Return the single ticket created
}));


///get all information
router.get('/get', async (req, res) => {
    try {
        const tickets = await Ticket.find()
            .populate({
                path: 'user_id',
                select: 'firstName lastName email'
            })
            .populate({
                path: 'show_id',
                select: 'photo show_time',
                populate: {
                    path: 'film_id',
                    select: 'title image'
                }
            })
            // Assuming Branch is a separate collection and should be populated
            .populate({
                path: 'branch_id',
                select: 'name'
            });

        const groupedByShow = tickets.reduce((acc, ticket) => {
            const key = ticket.show_id._id.toString();
            if (!acc[key]) {
                acc[key] = {
                    showName: ticket.show_id.film_id.title,
                    showPhoto: ticket.show_id.film_id.image,
                    showTime: ticket.show_id.show_time,
                    tickets: [],
                    branches: []
                };
            }

            // Append branch information uniquely
            const branchName = ticket.branch_id;
            
            if (!acc[key].branches.some(b => b.branchName === branchName)) {
                acc[key].branches.push({ branchName });
            }
            

            acc[key].tickets.push({
              userName: ticket.user_id ? ticket.user_id.firstName + ' ' + ticket.user_id.lastName : 'Unknown User',
              userEmail: ticket.user_id ? ticket.user_id.email : 'No Email',
              seatNumbers: ticket.seat_numbers.map(seat => seat.seatNumber + (seat.isBooked ? ' (booked)' : '')),
              price: ticket.price,
              discountDescription: ticket.discountDescription,
          });
          

            return acc;
        }, {});

        const response = Object.values(groupedByShow);
        res.json(response);
    } catch (error) {
        console.error("Error retrieving grouped tickets:", error);
        res.status(500).send({ message: "Error retrieving tickets", error: error.toString() });
    }
});

////////
// Function to get booked seats for a specific ticket by ticket ID
async function getBookedSeatsByShowAndBranch(showId, branchId) {
  try {
    const tickets = await Ticket.find({ show_id: showId, branch_id: branchId }, 'seat_numbers');
    if (!tickets || tickets.length === 0) {
      return [];
    }
    const bookedSeats = tickets.flatMap(ticket => 
      ticket.seat_numbers.filter(seat => seat.isBooked)
    );
    return bookedSeats;
  } catch (error) {
    console.error('Error fetching booked seats by show ID and branch ID:', error);
    throw error;
  }
}

  
  // API Endpoint to handle the GET request for booked seats by show ID and branch ID
router.get('/:showId/:branchId', async (req, res) => {
  try {
    const { showId, branchId } = req.params;
    const bookedSeats = await getBookedSeatsByShowAndBranch(showId, branchId);

    if (bookedSeats === null || bookedSeats.length === 0) {
      res.status(404).send('No booked seats found for this show and branch.');
    } else {
      res.status(200).json(bookedSeats);
    }
  } catch (error) {
    res.status(500).send('Server error occurred: ' + error.message);
  }
});


// Get all information for a specific user
router.get('/getU', async (req, res) => {
    const { user_id } = req.query; // استخدم req.query بدلاً من req.body
  
    try {
        const tickets = await Ticket.find({ user_id: user_id })  // Query only tickets of the given user
            .populate({
                path: 'user_id',
                select: 'firstName lastName email'
            })
            .populate({
                path: 'show_id',
                select: 'photo show_time',
                populate: {
                    path: 'film_id',
                    select: 'title image'
                }
            })
            .populate({
                path: 'branch_id',
                select: 'name'
            });
  
        const groupedByShow = tickets.reduce((acc, ticket) => {
            const key = ticket.show_id ? ticket.show_id._id.toString() : 'Unknown Show';
            if (!acc[key]) {
                acc[key] = {
                    showName: ticket.show_id && ticket.show_id.film_id ? ticket.show_id.film_id.title : 'Unknown Film',
                    showPhoto: ticket.show_id && ticket.show_id.film_id ? ticket.show_id.film_id.image : 'No Photo',
                    showTime: ticket.show_id ? ticket.show_id.show_time : 'Unknown Time',
                    tickets: [],
                    branches: []
                };
            }
  
            const branchName = ticket.branch_id ? ticket.branch_id.name : 'Unknown Branch';
            if (!acc[key].branches.some(b => b.branchName === branchName)) {
                acc[key].branches.push({ branchName });
            }
  
            acc[key].tickets.push({
                ticket_id: ticket._id, // تأكد من تضمين ticket_id هنا
                userName: ticket.user_id ? ticket.user_id.firstName + ' ' + ticket.user_id.lastName : 'Unknown User',
                userEmail: ticket.user_id ? ticket.user_id.email : 'No Email',
                seatNumbers: ticket.seat_numbers.map(seat => seat.seatNumber + (seat.isBooked ? ' (booked)' : '')),
                price: ticket.price,
                discountDescription: ticket.discountDescription,
            });
  
            return acc;
        }, {});
  
        const response = Object.values(groupedByShow);
        res.json(response);
    } catch (error) {
        console.error("Error retrieving grouped tickets:", error);
        res.status(500).send({ message: "Error retrieving tickets", error: error.toString() });
    }
});



module.exports = router;