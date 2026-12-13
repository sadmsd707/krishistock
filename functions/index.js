// Copyright (c) 2026 Shivshambhu Enterprises. All Rights Reserved.
// Firebase Cloud Functions for Krishistock Production Backend.

const admin = require("firebase-admin");
const { onDocumentCreated, onDocumentUpdated } = require("firebase-functions/v2/firestore");
const { onSchedule } = require("firebase-functions/v2/scheduler");
const logger = require("firebase-functions/logger");

admin.initializeApp();
const db = admin.firestore();

/**
 * Dispatches optional SMS alert via MSG91 or Twilio using environment variables.
 */
async function sendSmsAlert({ toPhone, message }) {
  const provider = (process.env.SMS_PROVIDER || "none").toLowerCase();
  if (!toPhone || provider === "none") {
    return;
  }

  const normalizedPhone = toPhone.startsWith("+") ? toPhone : `+91${toPhone}`;

  if (provider === "msg91") {
    const authKey = process.env.MSG91_AUTH_KEY;
    const senderId = process.env.MSG91_SENDER_ID || "KRISHI";
    const templateId = process.env.MSG91_TEMPLATE_ID;
    if (!authKey || !templateId) {
      logger.warn("MSG91 credentials missing; skipping SMS.");
      return;
    }
    const resp = await fetch("https://control.msg91.com/api/v5/flow/", {
      method: "POST",
      headers: {
        "Content-Type": "application/json",
        authkey: authKey,
      },
      body: JSON.stringify({
        template_id: templateId,
        sender: senderId,
        mobiles: normalizedPhone.replace("+", ""),
        message,
      }),
    });
    if (!resp.ok) {
      logger.error("MSG91 SMS failed", await resp.text());
    }
    return;
  }

  if (provider === "twilio") {
    const sid = process.env.TWILIO_ACCOUNT_SID;
    const token = process.env.TWILIO_AUTH_TOKEN;
    const from = process.env.TWILIO_FROM_NUMBER;
    if (!sid || !token || !from) {
      logger.warn("Twilio credentials missing; skipping SMS.");
      return;
    }
    const body = new URLSearchParams({
      To: normalizedPhone,
      From: from,
      Body: message,
    });
    const auth = Buffer.from(`${sid}:${token}`).toString("base64");
    const resp = await fetch(
      `https://api.twilio.com/2010-04-01/Accounts/${sid}/Messages.json`,
      {
        method: "POST",
        headers: {
          Authorization: `Basic ${auth}`,
          "Content-Type": "application/x-www-form-urlencoded",
        },
        body: body.toString(),
      },
    );
    if (!resp.ok) {
      logger.error("Twilio SMS failed", await resp.text());
    }
  }
}

/**
 * Triggered when a farmer reserves stock.
 * Sends FCM push notification + optional SMS alert to the shopkeeper.
 */
exports.onReservationCreated = onDocumentCreated(
  {
    document: "reservations/{reservationId}",
    region: "asia-south1",
  },
  async (event) => {
    const snap = event.data;
    if (!snap) return;

    const res = snap.data();
    if (!res || res.status !== "active") return;

    const [shopSnap, productSnap] = await Promise.all([
      db.collection("shops").doc(res.shopId).get(),
      db.collection("products").doc(res.productId).get(),
    ]);

    const shop = shopSnap.exists ? shopSnap.data() : null;
    const product = productSnap.exists ? productSnap.data() : null;
    if (!shop) return;

    const productTitle = product ? `${product.name} (${product.packSize})` : res.productId;
    const alertText =
      `${res.farmerName} reserved ${res.qty} ${product?.unit || "unit"} of ${productTitle}. Booking Code: ${res.code}`;

    if (shop.fcmToken) {
      try {
        await admin.messaging().send({
          token: shop.fcmToken,
          notification: {
            title: "New Krishistock Hold!",
            body: alertText,
          },
          data: {
            reservationId: event.params.reservationId,
            code: String(res.code || ""),
            shopId: String(res.shopId || ""),
          },
        });
      } catch (err) {
        logger.error("FCM notification error", err);
      }
    }

    await sendSmsAlert({
      toPhone: shop.phone,
      message: alertText,
    });
  },
);

/**
 * Triggered when a shopkeeper marks a hold as handed over (completed).
 * Sends confirmation push notification to the farmer.
 */
exports.onReservationCompleted = onDocumentUpdated(
  {
    document: "reservations/{reservationId}",
    region: "asia-south1",
  },
  async (event) => {
    const before = event.data?.before?.data();
    const after = event.data?.after?.data();
    if (!before || !after) return;

    if (before.status === "active" && after.status === "completed") {
      const userSnap = await db.collection("users").doc(after.farmerId).get();
      const fcmToken = userSnap.exists ? userSnap.data()?.fcmToken : null;
      if (fcmToken) {
        try {
          await admin.messaging().send({
            token: fcmToken,
            notification: {
              title: "Krishistock Pickup Complete",
              body: `Your reservation (${after.code}) was handed over. Thank you!`,
            },
          });
        } catch (err) {
          logger.error("Farmer pickup FCM error", err);
        }
      }
    }
  },
);

/**
 * Scheduled every 10 minutes to expire active holds past their validTill timestamp,
 * automatically returning unclaimed stock back to live inventory.
 */
exports.expireStaleReservations = onSchedule(
  {
    schedule: "every 10 minutes",
    region: "asia-south1",
  },
  async () => {
    const now = admin.firestore.Timestamp.now();
    const expiredSnap = await db
      .collection("reservations")
      .where("status", "==", "active")
      .where("validTill", "<=", now)
      .limit(400)
      .get();

    if (expiredSnap.empty) return;

    const batch = db.batch();
    for (const doc of expiredSnap.docs) {
      batch.update(doc.ref, {
        status: "expired",
        expiredAt: admin.firestore.FieldValue.serverTimestamp(),
      });
    }
    await batch.commit();
    logger.info(`Expired ${expiredSnap.size} stale holds.`);
  },
);
