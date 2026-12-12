require("dotenv").config();
const { onRequest, onCall } = require("firebase-functions/v2/https");
const { onDocumentCreated, onDocumentUpdated } = require("firebase-functions/v2/firestore");
const { onSchedule } = require("firebase-functions/v2/scheduler");
const admin = require("firebase-admin");
const twilio = require("twilio");

admin.initializeApp();

const TWILIO_SID    = process.env.TWILIO_ACCOUNT_SID;
const TWILIO_TOKEN  = process.env.TWILIO_AUTH_TOKEN;
const TWILIO_VERIFY = process.env.TWILIO_VERIFY_SID;

// Send a notification to ALL of a user's stored FCM tokens (users/{uid}.fcmTokens,
// a string array written by the client). Returns a small result summary.
async function sendToUser(uid, notification, data) {
  const userDoc = await admin.firestore().collection("users").doc(uid).get();
  const tokens = (userDoc.data()?.fcmTokens || []).filter(Boolean);
  if (tokens.length === 0) return { success: false, reason: "No FCM token" };
  const resp = await admin.messaging().sendEachForMulticast({
    tokens,
    notification,
    data,
    apns: { payload: { aps: { badge: 1, sound: "default" } } },
  });
  return { success: true, sent: resp.successCount, failed: resp.failureCount };
}

exports.sendOtp = onRequest({ invoker: "public" }, async (req, res) => {
  res.set("Access-Control-Allow-Origin", "*");
  if (req.method === "OPTIONS") { res.status(204).send(""); return; }
  const { phone } = req.body;
  if (!phone) { res.status(400).json({ message: "Phone number required" }); return; }
  try {
    const client = twilio(TWILIO_SID, TWILIO_TOKEN);
    await client.verify.v2.services(TWILIO_VERIFY).verifications.create({ to: phone, channel: "sms" });
    res.json({ success: true });
  } catch (err) {
    console.error("sendOtp error:", err);
    res.status(500).json({ message: "Failed to send code. Try again." });
  }
});

exports.verifyOtp = onRequest({ invoker: "public" }, async (req, res) => {
  res.set("Access-Control-Allow-Origin", "*");
  if (req.method === "OPTIONS") { res.status(204).send(""); return; }
  const { phone, code } = req.body;
  if (!phone || !code) { res.status(400).json({ message: "Phone and code required" }); return; }
  try {
    const client = twilio(TWILIO_SID, TWILIO_TOKEN);
    const check = await client.verify.v2.services(TWILIO_VERIFY).verificationChecks.create({ to: phone, code });
    if (check.status !== "approved") { res.status(400).json({ message: "Incorrect code. Please try again." }); return; }
    let user;
    try { user = await admin.auth().getUserByPhoneNumber(phone); }
    catch { user = await admin.auth().createUser({ phoneNumber: phone }); }
    const firebaseToken = await admin.auth().createCustomToken(user.uid);
    res.json({ success: true, firebaseToken, uid: user.uid });
  } catch (err) {
    console.error("verifyOtp error:", err);
    res.status(500).json({ message: "Verification failed. Try again." });
  }
});

exports.sendPushNotification = onCall(async (request) => {
  if (!request.auth) throw new Error("Login required");
  const { targetUid, title, body, type, payload } = request.data;
  return await sendToUser(
    targetUid,
    { title, body },
    { type: type || "general", payload: JSON.stringify(payload || {}) },
  );
});

exports.onNewMatch = onDocumentCreated("matches/{uid}/list/{matchId}", async (event) => {
  const { uid } = event.params;
  const matchData = event.data.data();
  const matchedDoc = await admin.firestore().collection("users").doc(matchData.matchedUid).get();
  const matchedName = matchedDoc.data()?.firstName || "Someone";
  await sendToUser(
    uid,
    { title: "New match!", body: `You and ${matchedName} are compatible. Say hello.` },
    { type: "new_match", matchedUid: String(matchData.matchedUid || "") },
  );
});

exports.onSurveyCompleted = onDocumentUpdated("surveyTokens/{tokenId}", async (event) => {
  const before = event.data.before.data();
  const after = event.data.after.data();
  if (before.status === after.status || after.status !== "completed") return;
  const ownerDoc = await admin.firestore().collection("users").doc(after.ownerUid).get();
  const firstName = ownerDoc.data()?.firstName || "there";
  await sendToUser(
    after.ownerUid,
    { title: "Friend survey completed", body: `Hey ${firstName}, a friend just filled out your Parlor Slide survey.` },
    { type: "survey_completed", tokenId: String(event.params.tokenId || "") },
  );
});

// ---------------------------------------------------------------------------
// Weekly-question reminder push. Every Monday 6:00 PM America/Chicago. Sends to
// every user's fcmTokens, skipping anyone with notificationPrefs.weeklyQuestions
// === false.
// REQUIRES: Blaze + Cloud Scheduler API; APNs Auth Key in Firebase Console.
// ---------------------------------------------------------------------------
exports.sendWeeklyQuestionReminders = onSchedule(
  { schedule: "0 18 * * 1", timeZone: "America/Chicago" },
  async (event) => {
    const db = admin.firestore();
    const messaging = admin.messaging();

    const snap = await db.collection("users").get();
    const tokens = [];
    snap.forEach((doc) => {
      const data = doc.data() || {};
      const prefs = data.notificationPrefs || {};
      if (prefs.weeklyQuestions === false) return; // respect explicit opt-out
      for (const t of data.fcmTokens || []) {
        if (t) tokens.push(t);
      }
    });

    if (tokens.length === 0) {
      console.log("Weekly reminder: no FCM tokens to notify.");
      return;
    }

    const payload = {
      notification: {
        title: "New weekly questions 💬",
        body: "This week's questions are ready — answer them to sharpen your matches.",
      },
      data: { type: "weekly_questions" },
    };

    let sent = 0;
    let failed = 0;
    const stale = [];
    for (let i = 0; i < tokens.length; i += 500) {
      const batch = tokens.slice(i, i + 500);
      const resp = await messaging.sendEachForMulticast({ ...payload, tokens: batch });
      sent += resp.successCount;
      failed += resp.failureCount;
      resp.responses.forEach((r, idx) => {
        if (!r.success) {
          const code = r.error && r.error.code;
          if (
            code === "messaging/registration-token-not-registered" ||
            code === "messaging/invalid-registration-token"
          ) {
            stale.push(batch[idx]);
          }
        }
      });
    }
    console.log(`Weekly reminder: ${sent} sent, ${failed} failed, ${stale.length} stale tokens.`);
  }
);

// ---------------------------------------------------------------------------
// New-message push: when a message is created, notify the OTHER participant.
// ---------------------------------------------------------------------------
exports.onNewMessage = onDocumentCreated("conversations/{convId}/messages/{msgId}", async (event) => {
  const msg = event.data && event.data.data();
  if (!msg) return;
  const from = msg.from;
  const text = (msg.text || "").toString();
  const convDoc = await admin.firestore().collection("conversations").doc(event.params.convId).get();
  const conv = convDoc.data() || {};
  const participants = conv.participants || [];
  const toUid = participants.find((p) => p !== from);
  if (!toUid) return;
  const blk = await admin.firestore().collection("users").doc(toUid).collection("blocked").doc(from).get();
  if (blk.exists) return;
  const names = conv.names || {};
  const fromName = (names[from] || "New message").toString();
  const body = text.length > 120 ? text.slice(0, 117) + "..." : text;
  await sendToUser(
    toUid,
    { title: fromName, body: body },
    { type: "chat", convId: event.params.convId, otherName: fromName },
  );
});
