const { initializeApp } = require('firebase-admin/app');
const { getFirestore, FieldValue } = require('firebase-admin/firestore');
const { getMessaging } = require('firebase-admin/messaging');
const { onDocumentUpdated, onDocumentWritten } = require('firebase-functions/v2/firestore');
const { setGlobalOptions } = require('firebase-functions/v2');

initializeApp();
setGlobalOptions({ region: 'asia-southeast1', maxInstances: 5 });

const db = getFirestore();
const messaging = getMessaging();

async function sendToUser(uid, title, body, data = {}) {
  const userRef = db.collection('users').doc(uid);
  const userSnap = await userRef.get();
  const tokens = userSnap.get('fcmTokens');
  if (!Array.isArray(tokens) || tokens.length === 0) return;

  const response = await messaging.sendEachForMulticast({
    tokens,
    notification: { title, body },
    data: Object.fromEntries(
      Object.entries(data).map(([key, value]) => [key, String(value)]),
    ),
    android: {
      priority: 'high',
      notification: { channelId: 'queue_updates', sound: 'default' },
    },
    apns: { payload: { aps: { sound: 'default' } } },
  });

  const invalidTokens = [];
  response.responses.forEach((result, index) => {
    const code = result.error?.code;
    if (code === 'messaging/invalid-registration-token' ||
        code === 'messaging/registration-token-not-registered') {
      invalidTokens.push(tokens[index]);
    }
  });
  if (invalidTokens.length) {
    await userRef.update({ fcmTokens: FieldValue.arrayRemove(...invalidTokens) });
  }
}

exports.notifyTicketStatus = onDocumentUpdated('queues/{ticketId}', async (event) => {
  const before = event.data.before.data();
  const after = event.data.after.data();
  if (before.status === after.status ||
      !['called', 'done', 'skipped'].includes(after.status)) return;

  const messages = {
    called: ['It is your turn', `Ticket ${after.ticketNo} has been called.`],
    done: ['Queue update', `Ticket ${after.ticketNo} is complete.`],
    skipped: ['Queue update', `Ticket ${after.ticketNo} was skipped.`],
  };
  const [title, body] = messages[after.status];
  await sendToUser(after.userId, title, body, {
    type: after.status,
    ticketId: event.params.ticketId,
  });
});

// Business applications: tell super admins about new ones, and tell the
// applicant when the super admin approves or rejects.
exports.notifyBusinessApplication = onDocumentWritten('businessApplications/{uid}', async (event) => {
  const before = event.data.before.exists ? event.data.before.data() : null;
  const after = event.data.after.exists ? event.data.after.data() : null;
  if (!after || before?.status === after.status) return;

  if (after.status === 'pending') {
    const admins = await db.collection('users').where('role', '==', 'superadmin').get();
    await Promise.all(admins.docs.map((doc) => sendToUser(doc.id,
      'New business application',
      `${after.placeName || 'A business'} is waiting for your review.`,
      { type: 'application_pending', applicantUid: event.params.uid })));
    return;
  }

  if (after.status === 'approved') {
    await sendToUser(event.params.uid, 'Business approved',
      `${after.placeName || 'Your business'} is approved. Open QueueLess to manage your queue.`,
      { type: 'application_approved', placeId: after.placeId || '' });
  } else if (after.status === 'rejected') {
    await sendToUser(event.params.uid, 'Business application not approved',
      'Please check your business details in Profile & Settings and submit again.',
      { type: 'application_rejected' });
  }
});

exports.notifyAlmostTurn = onDocumentWritten('lines/{ticketId}', async (event) => {
  const line = event.data.after.data();
  if (!line || line.status !== 'waiting') return;

  const waitingSnap = await db.collection('lines')
    .where('placeId', '==', line.placeId)
    .where('status', '==', 'waiting')
    .get();
  const waiting = waitingSnap.docs
    .map((doc) => ({ id: doc.id, ...doc.data() }))
    .sort((a, b) => Number(b.priority) - Number(a.priority) || a.seq - b.seq);

  const queueDocs = await Promise.all(waiting.map((ticket) =>
    db.collection('queues').doc(ticket.id).get()));
  const queueById = new Map(queueDocs.map((doc) => [doc.id, doc.data()]));
  const userIds = [...new Set(queueDocs.map((doc) => doc.get('userId')).filter(Boolean))];
  const userDocs = await Promise.all(userIds.map((uid) => db.collection('users').doc(uid).get()));
  const aheadByUser = new Map(userDocs.map((doc) => [doc.id, Number(doc.get('alertAhead') || 2)]));

  for (let index = 0; index < waiting.length; index += 1) {
    const ticket = waiting[index];
    const queue = queueById.get(ticket.id);
    if (!queue || queue.status !== 'waiting') continue;
    const uid = queue.userId;
    const ahead = aheadByUser.get(uid) ?? 2;
    if (index !== ahead) continue;

    const ticketRef = db.collection('queues').doc(ticket.id);
    const marker = `ahead_${ahead}`;
    const claimed = await db.runTransaction(async (tx) => {
      const snapshot = await tx.get(ticketRef);
      if (!snapshot.exists || snapshot.get('status') !== 'waiting') return false;
      const sent = snapshot.get('pushAheadSent') || [];
      if (sent.includes(marker)) return false;
      tx.update(ticketRef, { pushAheadSent: FieldValue.arrayUnion(marker) });
      return true;
    });
    if (!claimed) continue;

    await sendToUser(uid, 'You are getting close',
      `${ahead} ${ahead === 1 ? 'person is' : 'people are'} ahead of you at ${queue.placeName || 'the business'}.`,
      { type: 'almost', ticketId: ticket.id, peopleAhead: ahead });
  }
});
