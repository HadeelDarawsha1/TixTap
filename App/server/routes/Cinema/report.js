const mongoose = require('mongoose');
const { hallTicket } = require('../../models/Cinema/hallTicket.js');
const { Ticket } = require("../../models/Cinema/ticket.js");
const { SnackTicket } = require("../../models/Cinema/ticketSnack.js");
const { Branch } = require("../../models/Cinema/branch.js");
const Film = require("../../models/Cinema/films.js");
const { Show } = require("../../models/Cinema/show.js");
const { Snack } = require("../../models/Cinema/snack.js");
const { Hall } = require("../../models/Cinema/hall.js");

const express = require('express');
const router = express.Router();

async function fetchData() {
    const movieTickets = await Ticket.find().populate({
        path: 'show_id',
        populate: { path: 'film_id' }
    }).exec();
    const snackTickets = await SnackTicket.find().exec();
    const specialReservations = await hallTicket.find().exec();
    const films = await Film.find().exec();
    const branches = await Branch.find().exec();
    const snacks = await Snack.find().exec();
    const shows = await Show.find().populate('film_id').exec();
    const halls = await Hall.find().exec();

    return {
        movieTickets,
        snackTickets,
        specialReservations,
        films,
        branches,
        snacks,
        shows,
        halls
    };
}

async function analyzeData() {
    const { movieTickets, snackTickets, specialReservations, films, branches, snacks, shows, halls } = await fetchData();

    const branchRevenue = {};

    // حساب أرباح تذاكر الأفلام لكل فرع
    movieTickets.forEach(ticket => {
        const branchId = ticket.branch_id || 'undefined';
        if (!branchRevenue[branchId]) {
            branchRevenue[branchId] = 0;
        }
        branchRevenue[branchId] += ticket.price;
    });

    // حساب أرباح تذاكر السناك لكل فرع
    snackTickets.forEach(ticket => {
        const branchId = ticket.branch_id || 'undefined';
        if (!branchRevenue[branchId]) {
            branchRevenue[branchId] = 0;
        }
        branchRevenue[branchId] += ticket.total_price;
    });

    // حساب أرباح الحجوزات الخاصة لكل فرع
    specialReservations.forEach(ticket => {
        const branchId = ticket.branch_id || 'undefined';
        if (!branchRevenue[branchId]) {
            branchRevenue[branchId] = 0;
        }
        branchRevenue[branchId] += ticket.price;
    });

    const movieCounts = {};
    movieTickets.forEach(ticket => {
        if (ticket.show_id && ticket.show_id.film_id) {
            const filmName = ticket.show_id.film_id.title;
            if (!movieCounts[filmName]) {
                movieCounts[filmName] = 0;
            }
            movieCounts[filmName] += ticket.seat_numbers.filter(seat => seat.isBooked).length;
        } else {
            console.log("Ticket missing show or film:", ticket);
        }
    });

    const mostWatchedMovie = Object.keys(movieCounts).reduce((a, b) => movieCounts[a] > movieCounts[b] ? a : b, '');

    const snackCounts = {};
    const sizeCounts = { S: 0, M: 0, L: 0 }; // Initialize size counts
    snackTickets.forEach(ticket => {
        ticket.sizeQuantities.forEach(sq => {
            sq.sizes.forEach(sizeDetail => {
                if (!snackCounts[sq.snack_id]) {
                    snackCounts[sq.snack_id] = 0;
                }
                snackCounts[sq.snack_id] += sizeDetail.quantity;
                // Increment the size count
                sizeCounts[sizeDetail.size] += sizeDetail.quantity;
            });
        });
    });

    const mostPopularSnackId = Object.keys(snackCounts).reduce((a, b) => snackCounts[a] > snackCounts[b] ? a : b, '');
    const mostPopularSnack = snacks.find(snack => snack._id.equals(mostPopularSnackId))?.snack_name || '';

    const mostPopularSnackSize = Object.keys(sizeCounts).reduce((a, b) => sizeCounts[a] > sizeCounts[b] ? a : b, ''); // Determine the most popular size

    const totalSpecialReservationsRevenue = specialReservations.reduce((total, ticket) => total + ticket.price, 0);
    const specialReservationsCount = specialReservations.length;

    const hallCounts = {
        specificMovie: 0,
        personalEvent: 0
    };
    halls.forEach(hall => {
        if (hall.booked) {
            hall.pricingDetails.forEach(detail => {
                const branchId = hall.branch_id || 'undefined';
                if (!branchRevenue[branchId]) {
                    branchRevenue[branchId] = 0;
                }
                branchRevenue[branchId] += detail.price;
            });
            if (hall.type === 'specific movie') {
                hallCounts.specificMovie++;
            } else if (hall.type === 'personal event') {
                hallCounts.personalEvent++;
            } else {
                console.log("Hall booking has an invalid type:", hall);
            }
        }
    });

    // حساب إجمالي أرباح السناك
    const totalSnackRevenue = snackTickets.reduce((acc, ticket) => acc + ticket.total_price, 0);

    // حساب إجمالي أرباح الحجوزات الخاصة
    const totalHallRevenue = specialReservations.reduce((total, ticket) => total + ticket.price, 0);

    // دمج إيرادات الفروع مع الإيرادات الكلية للحجوزات الخاصة
    const totalRevenue = Object.keys(branchRevenue).reduce((total, branch) => total + branchRevenue[branch], 0) + totalSpecialReservationsRevenue + totalSnackRevenue + totalHallRevenue;

    // تحديد أفضل فرع بناءً على الإيرادات مع استبعاد الفروع غير المحددة
    const bestBranch = Object.keys(branchRevenue).filter(branch => branch !== 'undefined').reduce((a, b) => branchRevenue[a] > branchRevenue[b] ? a : b, 'N/A');

    return {
        branchRevenue,
        mostWatchedMovie: mostWatchedMovie || 'N/A',
        mostPopularSnack,
        mostPopularSnackSize,
        totalSpecialReservationsRevenue,
        specialReservationsCount,
        hallCounts,
        totalSnackRevenue,
        totalHallRevenue,
        totalRevenue,
        bestBranch
    };
}

analyzeData().then(result => {
    console.log("Branch with highest revenue:", result.branchRevenue);
    console.log("Most watched movie:", result.mostWatchedMovie);
    console.log("Most popular snack:", result.mostPopularSnack);
    console.log("Most popular snack size:", result.mostPopularSnackSize);
    console.log("Total revenue from special reservations:", result.totalSpecialReservationsRevenue);
    console.log("Number of special reservations:", result.specialReservationsCount);
    console.log("Number of specific movie reservations:", result.hallCounts.specificMovie);
    console.log("Number of personal event reservations:", result.hallCounts.personalEvent);
    console.log("Total snack revenue:", result.totalSnackRevenue);
    console.log("Total hall revenue:", result.totalHallRevenue);
    console.log("Total revenue:", result.totalRevenue);
    console.log("Best branch:", result.bestBranch);
}).catch(console.error);

router.get('/', async (req, res) => {
    try {
        const report = await analyzeData();
        res.json(report);
    } catch (error) {
        res.status(500).json({ error: 'Failed to generate report', details: error.message });
    }
});

module.exports = router;
