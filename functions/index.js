// functions/index.js
const functions = require('firebase-functions');
const admin = require('firebase-admin');
admin.initializeApp();

exports.onCommentCreate = functions.firestore
  .document('produits/{productId}/commentaires/{commentId}')
  .onCreate(async (snap, context) => {
    const comment = snap.data();
    const productId = context.params.productId;

    // Récupère le produit
    const productSnap = await admin.firestore().doc('produits/' + productId).get();
    if (!productSnap.exists) return null;
    const product = productSnap.data();

    const vendeurId = product && product.vendeurId;
    if (!vendeurId) return null;

    // Récupère l'utilisateur (vendeur) pour son fcmToken
    const userSnap = await admin.firestore().doc('utilisateurs/' + vendeurId).get();
    if (!userSnap.exists) return null;
    const userData = userSnap.data();
    const fcmToken = userData && userData.fcmToken;

    // Prépare le message
    const texte = comment && comment.texte ? comment.texte : 'Nouveau commentaire';
    const payload = {
      notification: {
        title: 'Nouveau commentaire',
        body: texte.length > 120 ? texte.substring(0, 120) + '...' : texte,
      },
      data: {
        productId: productId,
        type: 'comment',
      }
    };

    // Sauvegarde la notification en base (historique pour UI)
    const notifDoc = {
      userId: vendeurId,
      productId: productId,
      message: payload.notification.body,
      date: admin.firestore.FieldValue.serverTimestamp(),
      lu: false,
      fromUserId: comment && comment.userId ? comment.userId : null,
    };

    // Debug
    console.log('Notification à ajouter:', notifDoc);
    await admin.firestore().collection('notifications').add(notifDoc);

    // Envoie push si token existe
    if (fcmToken) {
      try {
        await admin.messaging().sendToDevice(fcmToken, payload);
      } catch (err) {
        console.error('Erreur envoi FCM:', err);
      }
    }

    return null;
  });


// // functions/index.js
// const functions = require('firebase-functions');
// const admin = require('firebase-admin');
// admin.initializeApp();

// exports.onCommentCreate = functions.firestore
//   .document('produits/{productId}/commentaires/{commentId}')
//   .onCreate(async (snap, context) => {
//     const comment = snap.data();
//     const productId = context.params.productId;

//     // Récupère le produit
//     const productSnap = await admin.firestore().doc(`produits/${productId}`).get();
//     if (!productSnap.exists) return null;
//     const product = productSnap.data();

//     const vendeurId = product?.vendeurId;
//     if (!vendeurId) return null;

//     // Récupère l'utilisateur (vendeur) pour son fcmToken
//     const userSnap = await admin.firestore().doc(`utilisateurs/${vendeurId}`).get();
//     if (!userSnap.exists) return null;
//     const userData = userSnap.data();
//     const fcmToken = userData?.fcmToken;

//     // Prépare le message
//     const texte = comment?.texte ? comment.texte : 'Nouveau commentaire';
//     const payload = {
//       notification: {
//         title: 'Nouveau commentaire',
//         body: `${texte.length > 120 ? texte.substring(0,120) + '...' : texte}`,
//       },
//       data: {
//         productId: productId,
//         type: 'comment',
//       }
//     };

//     // Sauvegarde la notification en base (historique pour UI)
//     const notifDoc = {
//       userId: vendeurId,
//       productId,
//       message: payload.notification.body,
//       date: admin.firestore.FieldValue.serverTimestamp(),
//       lu: false,
//       fromUserId: comment?.userId ?? null,
//     };
//     // ✅ Ajoute ceci pour debug
//     console.log('Notification à ajouter:', notifDoc);
//     await admin.firestore().collection('notifications').add(notifDoc);

//     // Envoie push si token existe
//     if (fcmToken) {
//       try {
//         await admin.messaging().sendToDevice(fcmToken, payload);
//       } catch (err) {
//         console.error('Erreur envoi FCM:', err);
//       }
//     }

//     return null;
//   });
