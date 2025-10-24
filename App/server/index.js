const express = require('express');
const mongoose = require('mongoose');
const bodyParser = require('body-parser');
const path = require('path');
const cors = require('cors');
//const Joi = require('joi');

const app = express();
const port = process.env.PORT || 3000;

//const signupRoutes = require('./routes/signup');
//const loginRoutes = require('./routes/login');
//const filmsnRoutes = require('./routes/films');
//const code = require('./routes/emailforgetpass');

app.use(cors({
  origin: '*',  // This allows all domains; for security in production, specify your app's domain
}));


app.use(bodyParser.json());

mongoose.connect('mongodb+srv://amenathmn:aWDtH6Q1JDQF2T95@cluster0.4tfvzfz.mongodb.net/tixtapDB', {
  //useNewUrlParser: true,
  //useUnifiedTopology: true
}).then(() => {
  console.log('Successfully connected to MongoDB database');
}).catch(err => {
  console.error('Failed to connect to MongoDB database:', err.message);
});

app.get('/users', (req, res) => {
  res.send('Hello, users!');
});

//app.use(signupRoutes);
//app.use(loginRoutes);
//app.use(filmsnRoutes);
app.use("/signup",require("./routes/User/signup"));
app.use("/login",require("./routes/User/login"));
app.use("/users",require("./routes/User/user"));

app.use("/film",require("./routes/Cinema/films"));
app.use("/post",require("./routes/User/posts"));
app.use("/branch",require("./routes/Cinema/branch"));
app.use("/show",require("./routes/Cinema/show"));
app.use("/Snacks",require("./routes/Cinema/snack"));
app.use("/hall",require("./routes/Cinema/hall")) ;
app.use("/zft",require("./routes/Cinema/zft")) ;


app.use("/ticket",require("./routes/Cinema/ticket"));
app.use("/Sticket",require("./routes/Cinema/ticketSnack"));
app.use("/book",require("./routes/Cinema/bookingTicket"));

app.use("/card",require("./routes/User/card"));
app.use("/creditex",require("./routes/User/creditex"));

app.use("/chat",require("./routes/User/chat"));



app.use("/report",require("./routes/Cinema/report"));
app.use("/action",require("./routes/Cinema/adminAction"));

app.use("/notification",require("./routes/User/notification"));
//app.use("/check",require("./routes/User/check"));







//app.use("/send",require("./routes/User/user"));









//app.use(code);
//app.use(express.json());




// Endpoint to deliberately return a 500 status code
app.get('/error', (req, res) => {
  res.status(500).send('Internal Server Error');
});

app.listen(port, () => {
  console.log(`Server is running on port ${port}`);
});
