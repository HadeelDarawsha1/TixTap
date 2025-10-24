const express = require("express");
const router = express.Router();
const moment = require('moment');
const asyncHandler = require("express-async-handler");
const { User } = require("../../models/User/user.js");
const { Snack, validateCreateSnack, validateUpdateSnack } = require("../../models/Cinema/snack.js");
const { SnackTicket,validateCreateSnackTicket} = require("../../models/Cinema/ticketSnack.js");
const { Card, validateCreateCard, validateUpdateCard } = require("../../models/User/card.js");
const  {Branch,validateCreateBranch,validateUpdateBranch} = require("../../models/Cinema/branch.js");





/**
 * Update the sizes and quantities of snacks in an existing snack ticket
 * @route PUT /snack-tickets/:ticket_id/update
 * @access private
 */
router.put("/:ticket_id/update", asyncHandler(async (req, res) => {
    const { ticket_id } = req.params;
    const { sizeQuantities } = req.body;

    const snackTicket = await SnackTicket.findById(ticket_id);
    if (!snackTicket) {
        return res.status(404).json({ message: "Snack ticket not found" });
    }

    const card = await Card.findOne({ user_id: snackTicket.user_id });
    if (!card) {
        return res.status(404).json({ message: "User's card not found" });
    }

    let totalCost = 0;

    for (let item of sizeQuantities) {
        const snack = await Snack.findById(item.snack_id);
        if (!snack) {
            return res.status(404).json({ message: "Snack not found", snackId: item.snack_id });
        }

        for (let sizeDetail of item.sizes) {
            const snackSize = snack.sizes.find(s => s.size === sizeDetail.size);
            if (!snackSize || snackSize.quantity < sizeDetail.quantity) {
                return res.status(400).json({
                    message: "Insufficient stock available.",
                    size: sizeDetail.size,
                    requestedQuantity: sizeDetail.quantity,
                    availableQuantity: snackSize ? snackSize.quantity : 0
                });
            }

            snackSize.quantity -= sizeDetail.quantity;
            let itemCost = snackSize.price * sizeDetail.quantity;
            totalCost += itemCost;
        }
    }

    let discount = totalCost * 0.1;
    let discountedPrice = totalCost - discount;

    if (card.balance + snackTicket.total_price < discountedPrice) {
        return res.status(400).json({ message: "Insufficient card balance for the updated order." });
    }

    card.balance = card.balance + snackTicket.total_price - discountedPrice;
    snackTicket.sizeQuantities = sizeQuantities;
    snackTicket.total_price = discountedPrice;
    snackTicket.discountDescription = `10% discount applied: Originally ₪${totalCost.toFixed(2)}, now ₪${discountedPrice.toFixed(2)}`;

    await card.save();
    await snackTicket.save();

    res.status(200).json(snackTicket);
}));

/**
 * Create a new snack ticket
 * @route POST /snack-tickets/:user_id
 * @access private
 */
router.post("/:user_id", asyncHandler(async (req, res) => {
    const { user_id } = req.params;
    const { sizeQuantities } = req.body;

    const user = await User.findById(user_id);
    if (!user) {
        return res.status(404).json({ message: "User not found" });
    }

    const card = await Card.findOne({ user_id });
    if (!card) {
        return res.status(404).json({ message: "Card not found" });
    }

    let totalCost = 0;
    for (let item of sizeQuantities) {
        const snack = await Snack.findById(item.snack_id);
        if (!snack) {
            return res.status(404).json({ message: "Snack not found", snackId: item.snack_id });
        }

        for (let sizeDetail of item.sizes) {
            const snackSize = snack.sizes.find(s => s.size === sizeDetail.size);
            if (!snackSize || snackSize.quantity < sizeDetail.quantity) {
                return res.status(400).json({
                    message: "Insufficient stock available.",
                    size: sizeDetail.size,
                    requestedQuantity: sizeDetail.quantity,
                    availableQuantity: snackSize.quantity
                });
            }

            snackSize.quantity -= sizeDetail.quantity;
            let itemCost = snackSize.price * sizeDetail.quantity;
            totalCost += itemCost;
        }
    }

    let discount = totalCost * 0.1;
    let discountedPrice = totalCost - discount;
    let discountDescription = `10% discount applied: Originally ₪${totalCost.toFixed(2)}, now ₪${discountedPrice.toFixed(2)}`;

    if (card.balance < discountedPrice) {
        return res.status(400).json({ message: "Insufficient card balance." });
    }

    card.balance -= discountedPrice;

    const snackTicketData = {
        user_id,
        sizeQuantities,
        total_price: discountedPrice,
        discountDescription
    };

    const validation = validateCreateSnackTicket(snackTicketData);
    if (validation.error) {
        return res.status(400).send(validation.error.details[0].message);
    }

    const newSnackTicket = new SnackTicket(snackTicketData);
    await newSnackTicket.save();
    await card.save();

    res.status(201).json(newSnackTicket);
}));

///////////// Delete the ticket///////////////////



router.delete('/:ticket_id', asyncHandler(async (req, res) => {
    const { ticket_id } = req.params;

    // Fetch the snack ticket with necessary relations
    const snackTicket = await SnackTicket.findById(ticket_id);

    if (!snackTicket) {
        return res.status(404).json({ message: "Snack ticket not found" });
    }

    // Check if the ticket is within the allowed time frame for deletion (2 days)
    const createdAt = new Date(snackTicket.createdAt);
    const now = new Date();
    const diffTime = Math.abs(now - createdAt);
    const diffDays = Math.ceil(diffTime / (1000 * 60 * 60 * 24));

    if (diffDays > 2) {
        return res.status(403).json({ message: "Ticket can only be deleted within 2 days of purchase" });
    }

    // Fetch user's card
    const card = await Card.findOne({ user_id: snackTicket.user_id });
    if (!card) {
        return res.status(404).json({ message: "User's card not found" });
    }

    // Return funds to the card
    card.balance += snackTicket.total_price;
    await card.save();

    // Restock the snacks
    for (let item of snackTicket.sizeQuantities) {
        const snack = await Snack.findById(item.snack_id);
        if (!snack) {
            continue; // Skip if snack not found; in a robust system, you might handle this differently
        }

        for (let sizeDetail of item.sizes) {
            const size = snack.sizes.find(s => s.size === sizeDetail.size);
            if (size) {
                size.quantity += sizeDetail.quantity;  // Restoring the stock
            }
        }
        await snack.save();
    }

    // Delete the snack ticket using findByIdAndDelete
    await SnackTicket.findByIdAndDelete(ticket_id);

    res.json({ message: "Ticket deleted successfully, funds and inventory have been restored" });
}));








///////////////////////get ticket info ///////////////////////////
/////////////////////// to show in admin dashboard /////////////////////////////

router.get('/get', async (req, res) => {
    try {
        // Fetch all snack tickets and populate necessary fields
        const snackTickets = await SnackTicket.find()
            .populate({
                path: 'user_id',
                select: 'firstName lastName email'
            })
            .populate({
                path: 'sizeQuantities.snack_id',
                select: 'snack_name photo',
                populate: {
                    path: 'branch_id',
                    select: 'name'
                }
            });

        // Ensure we received an array from the database
        if (!Array.isArray(snackTickets) || snackTickets.length === 0) {
            console.log('No snack tickets found or the returned structure is not an array:', snackTickets);
            res.json([]); // Return an empty array if no tickets found
            return;
        }

        // Reduce the array of snack tickets into a structured object grouped by user
        const groupedByUser = snackTickets.reduce((acc, ticket) => {
            if (!ticket.user_id) {  // Check if user_id is not null
                console.log('Skipping a ticket with no associated user:', ticket);
                return acc;
            }

            const userKey = ticket.user_id._id.toString();
            if (!acc[userKey]) {
                acc[userKey] = {
                    userName: `${ticket.user_id.firstName} ${ticket.user_id.lastName}`,
                    userEmail: ticket.user_id.email,
                    orders: []
                };
            }

            ticket.sizeQuantities.forEach(sizeQuantity => {
                acc[userKey].orders.push({
                    snackName: sizeQuantity.snack_id.snack_name,
                    snackBranch: sizeQuantity.snack_id.branch_id ? sizeQuantity.snack_id.branch_id.name : "Unknown",
                    snackPhoto: sizeQuantity.snack_id.photo,
                    totalPrice: ticket.total_price,
                    sizes: sizeQuantity.sizes.map(sizeDetail => ({
                        size: sizeDetail.size,
                        quantity: sizeDetail.quantity
                    })),
                    discountDescription: ticket.discountDescription
                });
            });

            return acc;
        }, {});

        // Convert the object into an array of user objects with their orders
        const response = Object.values(groupedByUser);
        res.json(response);  // Send the response
    } catch (error) {
        console.error("Error retrieving grouped snack tickets:", error);
        res.status(500).send({ message: "Error retrieving snack tickets", error: error.toString() });
    }
});



module.exports = router;