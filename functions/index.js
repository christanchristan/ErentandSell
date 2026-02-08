const functions = require("firebase-functions");
const admin = require("firebase-admin");

admin.initializeApp();

exports.cleanupPendingHouses = functions.firestore
  .document("houses/{houseId}")
  .onCreate(async (snap, context) => {
    const data = snap.data();
    if (data.paymentStatus !== "Pending") return;

    const bucket = admin.storage().bucket();

    // Wait 5 minutes
    await new Promise(resolve => setTimeout(resolve, 5 * 60 * 1000));

    const freshSnap = await snap.ref.get();
    if (!freshSnap.exists) return;

    if (freshSnap.data().paymentStatus === "Pending") {
      const images = freshSnap.data().media?.houseImages || [];
      const videos = freshSnap.data().media?.houseVideos || [];

      for (const f of [...images, ...videos]) {
        if (f.path) {
          await bucket.file(f.path).delete().catch(() => {});
        }
      }

      await snap.ref.delete();
    }
  });
