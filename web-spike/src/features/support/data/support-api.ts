/** Support's data layer: `GET /support/{userId}/messages`. Sending a message is
 *  a write to the person's own thread, so the site reads and does not write. */

import type { Transport } from '@/lib/http';
import { type SupportMessage, type SupportRepository } from '../domain/support';

const text = (value: unknown): string => (typeof value === 'string' ? value.trim() : '');

export function parseThread(raw: unknown): SupportMessage[] {
  const source = (raw ?? {}) as Record<string, unknown>;
  const rows = Array.isArray(source.messages) ? source.messages : Array.isArray(raw) ? raw : [];
  return rows
    .map((entry) => (entry ?? {}) as Record<string, unknown>)
    .map((entry) => ({ sender: text(entry.sender), body: text(entry.body), at: text(entry.at) }))
    .filter((entry) => entry.body !== '');
}

export function createSupportRepository(transport: Transport): SupportRepository {
  return { thread: async () => parseThread(await transport<unknown>('/support/me/messages')) };
}
