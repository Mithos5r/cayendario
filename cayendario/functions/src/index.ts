import * as admin from 'firebase-admin';
import * as functions from 'firebase-functions';

admin.initializeApp();

const fcm = admin.messaging();

interface EventData {
  nombre?: string;
  fecha?: admin.firestore.Timestamp;
  invitedUserIds?: string[];
  creadorId?: string;
}

async function getUserDisplayName(userId: string): Promise<string> {
  try {
    const userDoc = await admin.firestore().collection('users').doc(userId).get();
    const data = userDoc.data();
    return data?.nombre ?? 'Someone';
  } catch {
    return 'Someone';
  }
}

async function getFcmTokens(userIds: string[]): Promise<string[]> {
  if (userIds.length === 0) return [];
  const tokensSnapshot = await admin.firestore()
    .collection('fcm_tokens')
    .where('userId', 'in', userIds)
    .get();
  return tokensSnapshot.docs.map(doc => doc.data().token as string);
}

async function sendPushNotification(
  tokens: string[],
  title: string,
  body: string,
  data?: Record<string, string>,
): Promise<void> {
  if (tokens.length === 0) return;
  const messages: admin.messaging.MulticastMessage = {
    tokens,
    notification: { title, body },
    data: { ...data, click_action: 'FLUTTER_NOTIFICATION_CLICK' },
  };
  try {
    await fcm.sendEachForMulticast(messages);
  } catch (error) {
    functions.logger.error('Error sending push notification:', error);
  }
}

export const onEventCreated = functions.firestore
  .document('events/{eventId}')
  .onCreate(async (snap, context) => {
    const event = snap.data() as EventData;
    const { eventId } = context.params;
    const invitedUserIds = event.invitedUserIds ?? [];
    const creatorId = event.creadorId ?? '';

    if (invitedUserIds.length === 0) return;

    const creatorName = await getUserDisplayName(creatorId);
    const tokens = await getFcmTokens(invitedUserIds);

    await sendPushNotification(
      tokens,
      'Event invitation',
      `${creatorName} invited you to ${event.nombre ?? 'an event'}`,
      { eventId, channel: 'events' },
    );
  });

export const onEventUpdated = functions.firestore
  .document('events/{eventId}')
  .onUpdate(async (change, context) => {
    const before = change.before.data() as EventData;
    const after = change.after.data() as EventData;
    const { eventId } = context.params;

    const oldInvited = new Set(before.invitedUserIds ?? []);
    const newInvited = after.invitedUserIds ?? [];
    const addedUsers = newInvited.filter(id => !oldInvited.has(id));

    if (addedUsers.length === 0) return;

    const creatorId = after.creadorId ?? '';
    const creatorName = await getUserDisplayName(creatorId);
    const tokens = await getFcmTokens(addedUsers);

    await sendPushNotification(
      tokens,
      'Event invitation',
      `${creatorName} invited you to ${after.nombre ?? 'an event'}`,
      { eventId, channel: 'events' },
    );
  });

export const onGroupMemberAdded = functions.firestore
  .document('groups/{groupId}/members/{userId}')
  .onCreate(async (snap, context) => {
    const { groupId, userId } = context.params;
    const memberData = snap.data();

    const groupDoc = await admin.firestore().collection('groups').doc(groupId).get();
    const groupData = groupDoc.data();

    const inviterName = memberData?.addedBy
      ? await getUserDisplayName(memberData.addedBy as string)
      : 'Someone';
    const groupName = groupData?.nombre ?? 'a group';

    const tokens = await getFcmTokens([userId]);

    await sendPushNotification(
      tokens,
      'Group invitation',
      `${inviterName} invited you to join ${groupName}`,
      { groupId, channel: 'groups' },
    );
  });
