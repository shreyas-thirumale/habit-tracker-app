/**
 * Import function triggers from their respective submodules:
 *
 * const {onCall} = require("firebase-functions/v2/https");
 * const {onDocumentWritten} = require("firebase-functions/v2/firestore");
 *
 * See a full list of supported triggers at https://firebase.google.com/docs/functions
 */

const functions = require("firebase-functions");
const { getCoachResponse } = require("./openai_service");


// Create and deploy your first functions
// https://firebase.google.com/docs/functions/get-started

// exports.helloWorld = onRequest((request, response) => {
//   logger.info("Hello logs!", {structuredData: true});
//   response.send("Hello from Firebase!");
// });
const habits = require("./src/features/habits/habits.functions");

exports.helloHabit = habits.helloHabit;

exports.chat = functions.https.onRequest(async (req, res) => {
  try {
    if (req.method !== "POST") {
      return res.status(405).send("Method Not Allowed");
    }

    const { messages, coachType } = req.body;
    if (!messages || !coachType) {
      return res.status(400).json({ error: "Missing messages or coachType" });
    }

    const content = await getCoachResponse(messages, coachType, functions.config().openai.key);
    res.json({ content });
  } catch (err) {
    console.error("OpenAI request failed", err);
    res.status(500).json({ error: "OpenAI request failed" });
  }
});
