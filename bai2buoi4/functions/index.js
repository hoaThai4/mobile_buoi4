const functions = require('firebase-functions');
const admin = require('firebase-admin');
admin.initializeApp();

exports.updateAverageRating = functions.firestore
  .document('reviews/{reviewId}')
  .onCreate(async (snap, ctx) => {
    const review = snap.data();
    const restaurantId = review.restaurantId;
    if (!restaurantId) return;

    const db = admin.firestore();
    const reviewsSnap = await db.collection('reviews')
      .where('restaurantId', '==', restaurantId).get();

    if (reviewsSnap.empty) return;

    let sum = 0, count = 0;
    reviewsSnap.forEach(doc => {
      const r = doc.data().rating;
      if (typeof r === 'number') { sum += r; count++; }
    });

    const avg = count ? sum / count : 0;
    await db.collection('restaurants').doc(restaurantId).set({
      rating: avg,
      totalReviews: count,
    }, { merge: true });
  });

// Send FCM when a notification document is created
exports.sendNotificationOnCreate = functions.firestore
  .document('notifications/{notifId}')
  .onCreate(async (snap, ctx) => {
    const data = snap.data();
    if (!data) return null;
    const targetUserId = data.targetUserId;
    if (!targetUserId) return null;

    const db = admin.firestore();
    try {
      const userDoc = await db.collection('users').doc(targetUserId).get();
      if (!userDoc.exists) {
        await db.collection('notifications').doc(snap.id).set({ sent: false, error: 'target user not found' }, { merge: true });
        return null;
      }
      const userData = userDoc.data();
      const token = userData && userData.fcmToken;
      if (!token) {
        await db.collection('notifications').doc(snap.id).set({ sent: false, error: 'no fcm token' }, { merge: true });
        return null;
      }

      const payload = {
        notification: {
          title: data.title || 'Thông báo',
          body: data.message || '',
        },
        data: {
          senderId: data.senderId || '',
          notificationId: snap.id,
        },
      };

      const response = await admin.messaging().send({ token: token, ...payload });
      await db.collection('notifications').doc(snap.id).set({ sent: true, sentAt: admin.firestore.FieldValue.serverTimestamp(), sendResponse: response }, { merge: true });
    } catch (err) {
      await db.collection('notifications').doc(snap.id).set({ sent: false, error: String(err) }, { merge: true });
    }
    return null;
  });
