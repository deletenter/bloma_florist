/**
 * Import function triggers from their respective submodules:
 *
 * const {onCall} = require("firebase-functions/v2/https");
 * const {onDocumentWritten} = require("firebase-functions/v2/firestore");
 *
 * See a full list of supported triggers at https://firebase.google.com/docs/functions
 */

const {setGlobalOptions} = require("firebase-functions");

// For cost control, you can set the maximum number of containers that can be
// running at the same time. This helps mitigate the impact of unexpected
// traffic spikes by instead downgrading performance. This limit is a
// per-function limit. You can override the limit for each function using the
// `maxInstances` option in the function's options, e.g.
// `onRequest({ maxInstances: 5 }, (req, res) => { ... })`.
// NOTE: setGlobalOptions does not apply to functions using the v1 API. V1
// functions should each use functions.runWith({ maxInstances: 10 }) instead.
// In the v1 API, each function can only serve one request per container, so
// this will be the maximum concurrent request count.
setGlobalOptions({maxInstances: 10});

const functions = require("firebase-functions");
const {onCall, HttpsError} = require("firebase-functions/v2/https");
const OpenAI = require("openai");

exports.translateToMalay = onCall(async (request) => {
  if (!request.auth) {
    throw new HttpsError("unauthenticated", "Login required.");
  }

  const text = String(request.data?.text || "").trim();
  if (!text) {
    throw new HttpsError("invalid-argument", "Missing 'text'.");
  }

  const apiKey = functions.config().openai.key;
  if (!apiKey) {
    throw new HttpsError(
      "failed-precondition",
      "Missing OpenAI API key in functions config (openai.key).",
    );
  }

  const client = new OpenAI({apiKey});

  const prompt = [
    "Translate the following text into Bahasa Melayu only.",
    "Output translation only.",
    "",
    text,
  ].join("\n");

  const resp = await client.responses.create({
    model: "gpt-4o-mini",
    input: prompt,
  });

  const translated = (
    resp.output_text ||
    resp.output?.[0]?.content?.[0]?.text ||
    ""
  ).toString().trim();

  return {translated};
});


// Create and deploy your first functions
// https://firebase.google.com/docs/functions/get-started

// exports.helloWorld = onRequest((request, response) => {
//   logger.info("Hello logs!", {structuredData: true});
//   response.send("Hello from Firebase!");
// });
