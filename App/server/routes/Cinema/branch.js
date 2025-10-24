const express = require("express");
const router= express.Router();
const asyncHandler =require("express-async-handler");
const Joi = require('joi');

const  {Branch,validateCreateBranch,validateUpdateBranch} = require("../../models/Cinema/branch.js");
//const  User= require("/home/amna/flutter/test_1/server/models/User/user.js");
const  {User, verifyAdmin} = require("../../models/User/user.js");



/**
 * Create a new branch
 * @route POST /api/branches
 * @method POST
 * @access Private (Admins only)
 */
router.post("/", asyncHandler(async (req, res) => {
  

  const { error } = validateCreateBranch(req.body);
  if (error) {
    return res.status(400).send(error.details[0].message);
  }

  const newBranch = new Branch({
    name: req.body.name,
    address: req.body.address,
    phoneNumber: req.body.phoneNumber,
    rooms: req.body.rooms
  });

  try {
    const savedBranch = await newBranch.save();
    res.status(201).json(savedBranch);
  } catch (err) {
    res.status(500).json({ message: "Failed to create branch", error: err.message });
  }
}));

/**
 * Update an existing branch
 * @route PUT /api/branches/:branchId
 * @method PUT
 * @access Private (Admins only)
 */
router.put("/:branchId", asyncHandler(async (req, res) => {
  
  const { error } = validateUpdateBranch(req.body);
  if (error) {
    return res.status(400).json({ message: error.details[0].message });
  }

  const updatedBranch = await Branch.findByIdAndUpdate(req.params.branchId, {
    $set: {
      name: req.body.name,
      address: req.body.address,
      phoneNumber: req.body.phoneNumber,
      rooms: req.body.rooms
    }
  }, { new: true });

  if (!updatedBranch) {
    return res.status(404).json({ message: "Branch not found" });
  }

  res.status(200).json(updatedBranch);
}));





/**
 * Delete branch
 * @route 
 * @method 
 * @access 
 */

router.delete("/:branchid",asyncHandler(async(req,res)=>{
   
    const bran =await Branch.findById(req.params.branchid);
     if (bran) {
         await Branch.findByIdAndDelete(req.params.branchid);
         res.status(200).json({ message: "branch has been deleted"});
     }
     else{
         res.status(404).json({ message: "branch not found"});
     }
   
 }));

 /**
 * @desc   Get all branches name
 * @route  
 * @method GET
 * @access private
 */
router.get("/", asyncHandler(async (req, res) => {
  const branche = await Branch.find({}, { _id: 1, name: 1 });
  res.status(200).json(branche);
}));

 /**
 * @desc   Get all branches name
 * @route  
 * @method GET
 * @access private
 */
 router.get("/:branchId/brooms", asyncHandler(async (req, res) => {
  const branche = await Branch.find({}, { _id: 1, rooms: 1 });
  res.status(200).json(branche);
}));

/**
 * @desc   Get all branches with all details
 * @route  /api/branches (you should specify the full route based on your API structure)
 * @method GET
 * @access private
 */
router.get("/all", asyncHandler(async (req, res) => {
  const branches = await Branch.find(); // Removed field projection to get all details
  res.status(200).json(branches);
}));


// GET request to fetch room details (rows and columns) for a specific room in a branch by ObjectId
router.get('/:branchId/room/:roomId', async (req, res) => {
  try {
      const { branchId, roomId } = req.params;

      // Find the branch by ID
      const branch = await Branch.findById(branchId);

      if (!branch) {
          return res.status(404).send('Branch not found');
      }

      // Find the room by ObjectId within the branch
      const room = branch.rooms.id(roomId);

      if (!room) {
          return res.status(404).send('Room not found in this branch');
      }

      // Respond with the rows and columns of the specified room
      res.send({
          roomNumber: room.room_number,
          rows: room.rows,
          columns: room.columns
      });
  } catch (error) {
      console.log(error);
      res.status(500).send('Server error');
  }
});





  module.exports =router;

