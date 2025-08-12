const { onRequest } = require("firebase-functions/v2/https");
const admin = require("../../services/firebaseAdmin");

exports.helloHabit = onRequest((req, res) => {
  res.json({
    message: "Hello from Habits backend!",
    firestoreConnected: !!admin.firestore,
  });
});

