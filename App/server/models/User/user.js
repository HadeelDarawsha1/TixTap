const mongoose = require('mongoose');
const Joi = require('joi');


const userSchema = new mongoose.Schema({

  firstName:{
    type:String,
    required:true,
    trim:true,
    minlength:3,
    maxlength:10,

  },
  lastName:{
    type:String,
    required:true,
    trim:true,
    minlength:3,
    maxlength:10,
  },
  email:{
    type:String,
    required:true,
    trim:true,
    minlength:5,
    maxlength:30,
    unique:true,
},
username:{
  type:String,
  required:true,
  trim:true,
  minlength:3,
  maxlength:10,
  unique:true,

},
password:{
  type:String,
  required:true,
  trim:true,
  minlength:6,
},

isAdmin:{
  type:Boolean,
  default:false,
},
profilepicture:{
  type:String,
  default:"default.jpg", // Set a default photo filename
},
gender:{
  type:String,
  //required:true,
 // trim:true,
  enum: ['Male', 'Female','']

}, 
},
{ timestamps: true }
);

const User = mongoose.model('User', userSchema);


function verifyAdmin(req,res,next) {
  
      if(req.user.id === req.params.id || req.user.isAdmin){
          next();
      }else{
          return res.status(403).json({message:"you are not allowed"})
      }
  
}

/*
function validateUser(obj) {
  const schema = Joi.object({
    firstNamr: Joi.string().required().trim().min(3).max(10),
    lastName: Joi.string().required().trim().min(3).max(10),
    email: Joi.string().required().trim().min(5).max(30).unique(),
    username: Joi.string().required().trim().min(3).max(10).unique(),
    password: Joi.string().required().trim().min(6),
    isAdmin: Joi.boolean().default(false),
    profilepicture: Joi.string().default("userimages/default.jpeg"),
    gander: Joi.string().trim().valid('Male', 'Female','')
  });

  return schema.validate(obj);
}
*/

//Validate Register User
function validateRegisterUser(obj){
  const schema = Joi.object({
    firstName: Joi.string().trim().min(3).max(10),
    lastName: Joi.string().trim().min(3).max(10),
    email: Joi.string().trim().min(5).max(30),
    username: Joi.string().trim().min(3).max(10),
    password: Joi.string().trim().min(6),
    isAdmin: Joi.boolean().default(false),
    profilepicture: Joi.string().default("userimages/default.jpeg"),
    gender: Joi.string().trim().valid('Male', 'Female','')
  });

  return schema.validate(obj);
}
/*
//validate login user
function validateLoginUser(obj){
  const schema = Joi.object({
      email: Joi.string().trim().min(5).max(30).required().email(),
      password: Joi.string().trim().min(6).required(),
  });

  return schema.validate(obj);
}

//validate update user 
function validateUpdateUser(obj){
  const schema = Joi.object({
    firstNamr: Joi.string().required().trim().min(3).max(10),
     lastName: Joi.string().required().trim().min(3).max(10),
     email: Joi.string().required().trim().min(5).max(30).unique(),
     username: Joi.string().required().trim().min(3).max(10).unique(),
     password: Joi.string().required().trim().min(6),
     isAdmin: Joi.boolean().default(false),
     profilepicture: Joi.string().default("userimages/default.jpeg"),
     gander: Joi.string().trim().valid('Male', 'Female','')
  });

  return schema.validate(obj);
}

module.exports = {
  User,
  validateUser,
  validateUpdateUser,
  validateLoginUser,
  validateRegisterUser
}





//function validateUser(obj) {
 // const schema = Joi.object({
 //   firstNamr: Joi.string().required().trim().min(3).max(10),
   // lastName: Joi.string().required().trim().min(3).max(10),
    //email: Joi.string().required().trim().min(5).max(30).unique(),
    //username: Joi.string().required().trim().min(3).max(10).unique(),
    //password: Joi.string().required().trim().min(6),
    //isAdmin: Joi.boolean().default(false),
    //profilepicture: Joi.string().default("userimages/default.jpeg"),
    //gander: Joi.string().trim().valid('Male', 'Female')
  //});

 // r//eturn schema.validate(obj);
//}

/*
function validateUpdateUser(obj){
  const schema = Joi.object({
    firstNamr: Joi.string().required().trim().min(3).max(10),
     lastName: Joi.string().required().trim().min(3).max(10),
     email: Joi.string().required().trim().min(5).max(30).unique(),
     username: Joi.string().required().trim().min(3).max(10).unique(),
     password: Joi.string().required().trim().min(6),
     isAdmin: Joi.boolean().default(false),
     profilepicture: Joi.string().default("userimages/default.jpeg"),
     gander: Joi.string().trim().valid('Male', 'Female')
  });

  return schema.validate(obj);
}
*/


module.exports = {
  User,
  verifyAdmin,
  validateRegisterUser
};


//module.exports=User;
