// OPTIONAL: server-side push notification when a customer places an order.
// Requires the Firebase Blaze (pay-as-you-go) plan to deploy Cloud Functions.
// Deploy from a computer / Codespace with the Firebase CLI:
//   npm i -g firebase-tools && firebase login && firebase init functions
//   (copy this file over functions/index.js; use Node 20) && firebase deploy --only functions
// The admin app already subscribes every signed-in admin phone to the "new_orders" topic.

const { onDocumentCreated } = require('firebase-functions/v2/firestore');
const { initializeApp } = require('firebase-admin/app');
const { getMessaging } = require('firebase-admin/messaging');

initializeApp();

exports.notifyNewOrder = onDocumentCreated('orders/{orderId}', async (event) => {
  const order = event.data && event.data.data();
  if (!order) return;
  await getMessaging().send({
    topic: 'new_orders',
    notification: {
      title: 'New order ' + order.orderId,
      body: order.customerName + ' • Rs. ' + order.total + ' • ' + order.orderType,
    },
    android: { priority: 'high', notification: { sound: 'default', channelId: 'high_importance_channel' } },
    data: { orderId: String(order.orderId) },
  });
});
