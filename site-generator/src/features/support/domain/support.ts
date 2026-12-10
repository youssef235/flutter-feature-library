/** The conversation with the shop, as the site speaks about it. The wire shape
 *  is the app's own (`GET /support/{userId}/messages`, on the app-token
 *  allow-list). */

export type SupportMessage = { sender: string; body: string; at: string };

export const noMessages: SupportMessage[] = [];

export function senderLabel(sender: string): string {
  const key = sender.toLowerCase();
  if (key === 'user' || key === 'customer') return 'انت';
  if (key === 'agent' || key === 'support' || key === 'shop') return 'خدمة العملاء';
  return sender;
}

export type SupportRepository = { thread(): Promise<SupportMessage[]> };
