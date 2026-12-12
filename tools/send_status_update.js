
const { initializeApp, cert } = require('firebase-admin/app');
const { getMessaging } = require('firebase-admin/messaging');

// Initialize Firebase Admin
const serviceAccount = require('./service-account.json');

initializeApp({
  credential: cert(serviceAccount),
});

// Get command-line arguments
const [orderId, status] = process.argv.slice(2);

if (!orderId || !status) {
  console.log('Usage: node send_status_update.js <orderId> <status>');
  process.exit(1);
}

// Format status
const pretty = status
  .split('_')
  .map((w) => w.charAt(0).toUpperCase() + w.slice(1))
  .join(' ');

// Send notification
async function sendNotification() {
  try {
    const messageId = await getMessaging().send({
      topic: 'orders',

      notification: {
        title: 'Order status updated',
        body: `Order ${orderId} is now ${pretty}`,
      },

      data: {
        orderId: orderId,
        status: status,
      },

      android: {
        priority: 'high',
      },
    });

    console.log('Notification sent:', messageId);
  } catch (error) {
    console.error('Failed:', error.message);
    process.exitCode = 1;
  }
}

sendNotification();
