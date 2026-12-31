import { initializeApp } from 'firebase-admin/app';
import { getAuth } from 'firebase-admin/auth';
import {
  DocumentReference,
  FieldValue,
  getFirestore,
  QueryDocumentSnapshot,
} from 'firebase-admin/firestore';
import {
  FidMulticastMessage,
  getMessaging,
  MulticastMessage,
} from 'firebase-admin/messaging';
import {
  onDocumentCreated,
  onDocumentDeleted,
} from 'firebase-functions/v2/firestore';

initializeApp();
const db = getFirestore();
const messaging = getMessaging();

export const cleanupDeletedHall = onDocumentDeleted(
  { document: 'halls/{hallId}', region: 'me-central1' },
  async (event) => {
    const hall = event.data?.data();
    if (!hall) return;

    const hallId = event.params.hallId;
    const eventSnapshot = await db
      .collection('events')
      .where('hallId', '==', hallId)
      .get();
    for (let start = 0; start < eventSnapshot.docs.length; start += 450) {
      const batch = db.batch();
      for (const eventDocument of eventSnapshot.docs.slice(start, start + 450)) {
        batch.delete(eventDocument.ref);
      }
      await batch.commit();
    }

    const subAdminId = typeof hall.subAdminId === 'string'
      ? hall.subAdminId.trim()
      : '';
    if (!subAdminId) return;

    await db.collection('users').doc(subAdminId).delete();
    try {
      await getAuth().deleteUser(subAdminId);
    } catch (error) {
      if ((error as { code?: string }).code !== 'auth/user-not-found') throw error;
    }
  },
);

function normalizedId(value: unknown): string | null {
  if (typeof value !== 'string') return null;
  const result = value.trim().toLowerCase();
  return result.length > 0 ? result : null;
}

function eventTitle(data: Record<string, unknown>): string {
  if (typeof data.title === 'string' && data.title.trim()) return data.title.trim();
  const labels: Record<string, string> = {
    death: 'مناسبة عزاء جديدة',
    party: 'دعوة إلى حفل جديد',
    other: 'مناسبة جديدة',
  };
  const type = typeof data.type === 'string' ? data.type : '';
  return labels[type] ?? 'مناسبة جديدة';
}

function dateText(value: unknown): string {
  if (value instanceof Date) return value.toISOString();
  if (value && typeof value === 'object' && 'toDate' in value) {
    return (value as { toDate: () => Date }).toDate().toISOString();
  }
  return typeof value === 'string' ? value : '';
}

export const notifyRegionOnEventCreated = onDocumentCreated(
  { document: 'events/{eventId}', region: 'me-central1' },
  async (event) => {
    const eventData = event.data?.data();
    if (!eventData) return;

    const hallId = typeof eventData.hallId === 'string' ? eventData.hallId : null;
    if (!hallId) return;
    const hallSnapshot = await db.collection('halls').doc(hallId).get();
    const hall = hallSnapshot.data();
    const subRegionId = normalizedId(eventData.subRegionId ?? hall?.subRegionId);
    const governorateId = normalizedId(eventData.governorateId ?? hall?.governorateId);
    if (!subRegionId) return;

    const userSnapshots = await Promise.all([
      db.collection('users').where('subRegionId', '==', subRegionId).get(),
      db.collection('users').where('regionId', '==', subRegionId).get(),
    ]);
    const users = new Map<string, QueryDocumentSnapshot>();
    for (const snapshot of userSnapshots) {
      for (const doc of snapshot.docs) users.set(doc.id, doc);
    }

    const fidOwners = new Map<string, QueryDocumentSnapshot>();
    const tokenOwners = new Map<string, QueryDocumentSnapshot>();
    for (const user of users.values()) {
      const data = user.data();
      const fids = new Set<string>();
      if (typeof data.fcmInstallationId === 'string' && data.fcmInstallationId.trim()) {
        fids.add(data.fcmInstallationId.trim());
      }
      if (Array.isArray(data.fcmInstallationIds)) {
        for (const fid of data.fcmInstallationIds) {
          if (typeof fid === 'string' && fid.trim()) fids.add(fid.trim());
        }
      }
      for (const fid of fids) fidOwners.set(fid, user);

      const tokens = new Set<string>();
      if (typeof data.fcmToken === 'string' && data.fcmToken.trim()) tokens.add(data.fcmToken.trim());
      if (Array.isArray(data.fcmTokens)) {
        for (const token of data.fcmTokens) {
          if (typeof token === 'string' && token.trim()) tokens.add(token.trim());
        }
      }
      for (const token of tokens) tokenOwners.set(token, user);
    }
    const fids = [...fidOwners.keys()];
    const tokens = [...tokenOwners.keys()];
    if (fids.length === 0 && tokens.length === 0) return;

    const title = eventTitle(eventData);
    const description = typeof eventData.notes === 'string' ? eventData.notes : '';
    const eventId = event.params.eventId;
    const messageBase: Omit<FidMulticastMessage, 'fids'> = {
      notification: { title, body: description || 'تمت إضافة مناسبة جديدة في منطقتك' },
      data: {
        eventId,
        title,
        description,
        region: subRegionId,
        governorateId: governorateId ?? '',
        startAt: dateText(eventData.startAt),
        endAt: dateText(eventData.endAt),
      },
      android: { priority: 'high', notification: { channelId: 'events' } },
      apns: { payload: { aps: { sound: 'default' } } },
    };

    const sendAndClean = async (
      destinations: string[],
      owners: Map<string, QueryDocumentSnapshot>,
      kind: 'fid' | 'token',
    ) => {
      for (let offset = 0; offset < destinations.length; offset += 500) {
        const batch = destinations.slice(offset, offset + 500);
        const result = kind === 'fid'
          ? await messaging.sendEachForMulticast({
              ...messageBase,
              fids: batch,
            } as FidMulticastMessage)
          : await messaging.sendEachForMulticast({
              ...messageBase,
              tokens: batch,
            } as MulticastMessage);
        const invalidByUser = new Map<string, { ref: DocumentReference; invalid: string[] }>();
        result.responses.forEach((response, index) => {
          if (response.success) return;
          const code = response.error?.code;
          if (code !== 'messaging/registration-token-not-registered' && code !== 'messaging/invalid-registration-token') return;
          const user = owners.get(batch[index]);
          if (!user) return;
          const entry = invalidByUser.get(user.id) ?? { ref: user.ref, invalid: [] };
          entry.invalid.push(batch[index]);
          invalidByUser.set(user.id, entry);
        });
        await Promise.all([...invalidByUser.values()].map(async ({ ref, invalid }) => {
          const current = (await ref.get()).data() ?? {};
          if (kind === 'fid') {
            const primary = typeof current.fcmInstallationId === 'string' && invalid.includes(current.fcmInstallationId)
              ? null
              : current.fcmInstallationId ?? null;
            await ref.set({
              fcmInstallationIds: FieldValue.arrayRemove(...invalid),
              fcmInstallationId: primary,
            }, { merge: true });
          } else {
            const primary = typeof current.fcmToken === 'string' && invalid.includes(current.fcmToken)
              ? null
              : current.fcmToken ?? null;
            await ref.set({
              fcmTokens: FieldValue.arrayRemove(...invalid),
              fcmToken: primary,
            }, { merge: true });
          }
        }));
      }
    };
    await sendAndClean(fids, fidOwners, 'fid');
    await sendAndClean(tokens, tokenOwners, 'token');
  },
);
