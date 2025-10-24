const express = require("express");
const router = express.Router();
const asyncHandler = require("express-async-handler");
//const express = require('express');
const nodemailer = require('nodemailer');

const  {User, verifyAdmin,validateRegisterUser} = require("../../models/User/user.js");
//const path = require('path');
//const User = require(path.join(__dirname, 'models', 'User', 'user.js'));

const multer = require('multer');
const path = require('path');


const storage = multer.diskStorage({
    destination: function(req, file, cb) {
      
      cb(null, 'C:/Users/CRC/Desktop/flutter_application_1/userimages');
    },
    filename: function(req, file, cb) {
        cb(null, file.originalname); // Set the filename for the uploaded image
    }
  });
  
  // Initialize multer with the configured storage
  const upload = multer({ storage });
  
  
  /**
   * @desc   update user with photo
   * @route /api/auth/:id
   * @method PUT
   * @access private
   */
  router.put("/:id/photo", upload.single('profilepicture'), asyncHandler(async(req, res) => {
  
    //  const { error } = validateUpdateUser(req.body);
      const updatedData = {};
  
      // Update photo if uploaded, otherwise keep the existing one
      if (req.file) {
          updatedData.profilepicture = req.file.filename;
      }
  
      const updatedUser = await User.findByIdAndUpdate(req.params.id, { $set: { ...req.body, ...updatedData } }, { new: true }).select("-password");
      res.status(200).json(updatedUser);
  }));

/**
 * PUT - Update the password
 * @route /api/users
 * @method PUT
 * @access private 
 **/


router.put("/", asyncHandler(async (req, res) => {
    const { email, password } = req.body;

    // Find the user by email
    const user = await User.findOne({ email });

    if (!user) {
        return res.status(404).json({ message: "User not found" });
    }

    // Update the user's password
    user.password = password;
    await user.save();

    res.status(200).json(user);
}));


/**
 * PUT - isAdmin?
 * @route 
 * @method PUT
 * @access private 
 
*/

router.put("/:id/:pass", asyncHandler(async (req, res) => {
    try {
      // Check if the password in the request params is correct
      if (req.params.pass === "123456789") {
        // Allow updating isAdmin field
        const user = await User.findByIdAndUpdate(req.params.id, {
          $set: {
            isAdmin: req.body.isAdmin,
          }
        }, { new: true });
        
        return res.status(200).json(user);
      } else {
        return res.status(403).json({ message: "Incorrect authorization. You are not allowed to update, you are not admin." });
      }
    } catch (error) {
      console.error("Error:", error);
      return res.status(500).json({ message: "Internal Server Error" });
    }
  }));


  router.post('/send-email', async (req, res) => {
    const { email, code } = req.body;
    const transporter = nodemailer.createTransport({
        service: 'gmail',
        auth: {
            user: 's11941236@stu.najah.edu',
            pass: 'am0568138500na277'
        }
    });

    const mailOptions = {
        from: 's11941236@stu.najah.edu',
        to: email,
        subject: 'Reset Password Verification Code',
        text: `Your reset code is: ${code}`
    };

    try {
        await transporter.sendMail(mailOptions);
        res.send('Email sent successfully');
    } catch (error) {
        console.error('Failed to send email:', error);
        res.status(500).send('Failed to send email');
    }
});

/**
 * update user
 * @route 
 * @method Put
 * @access 
 */
router.put("/:id",asyncHandler(async(req,res)=>{
    const userr = await User.findById(req.params.id);
    
    // If user not found, return 404
    if (!userr) {
      return res.status(404).json({ message: "User not found" });
    }
    const { error }= validateRegisterUser(req.body);


    if(error){
      return res.status(400).json({ message:error.details[0].message});
    }
    
    const user = await User.findByIdAndUpdate(req.params.id,{
        $set: {
            firstName:req.body.firstName,
            lastName: req.body.lastName,
            email: req.body.email,
            username: req.body.username ,
            profilepicture: req.body.profilepicture,
            gender:req.body.gender,


        }
    
       },{new:true});
       res.status(200).json(user);
      // res.status(200).json({message:"Update Done"});
      
 
}));


  
  
/**
 * @desc  Get all users 
 * @route /api/users
 * @method Get
 * @access private (only admin can get all users)
 
router.get("/",verifyTokenandAdmin,asyncHandler(async(req,res)=>{
   
   const users =await User.find().select("-password");

       res.status(200).json(users);
       
 
}));
*/

/**
 * @desc  Get  users by id  
 * @route /api/users/"id"
 * @method Get
 * @access private (only admin can get all users and users himself)
 
router.get("/:id", verifyTokenandAuthorization, asyncHandler(async (req, res) => {
    const user = await User.findById(req.params.id).select("-password");
    if (user) {
        res.status(200).json(user);
    } else {
        res.status(404).json({ message: "User not found" });
    }
}));

*/
/**
 * @desc  Delete
 * @route /api/users/"id"
 * @method Delete
 * @access private (only admin can get all users and users himself)
 
router.delete("/:id", verifyTokenandAuthorization, asyncHandler(async(req, res) => {
    const user = await User.findById(req.params.id).select("-password");
    if (user) {
        await User.findByIdAndDelete(req.params.id);
        res.status(200).json({ message: "User has been deleted" });
    } else {
        res.status(404).json({ message: "User not found" });
    }
}));

*/



// get all user 
router.get('/getuser', async (req, res) => {
  const users = await User.find();
  res.send(users);
});


router.get('/info/:userId', async (req, res) => {
  try {
    const user = await User.findById(req.params.userId);
    if (!user) {
      return res.status(404).send({ message: 'User not found' });
    }
    res.json({
      firstName: user.firstName,
      lastName: user.lastName,
      // Include other user details as needed
    });
  } catch (error) {
    console.error('Error fetching user details:', error);
    res.status(500).send({ message: 'Failed to fetch user details' });
  }
});








module.exports =router;