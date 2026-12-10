/** The auth endpoints, through the site's own proxy, which holds the token. */

import type { Transport } from '@/lib/http';
import type { AuthRepository, Session, SignInInput, SignUpInput } from '../domain/session';

export function createAuthRepository(transport: Transport): AuthRepository {
  return {
    session: () => transport<Session>('/session'),
    signIn: (input: SignInInput) =>
      transport<Session>('/app-auth/login', {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify(input),
      }),
    signUp: (input: SignUpInput) =>
      transport<Session>('/app-auth/register', {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify(input),
      }),
    signOut: async () => {
      await transport<{ ok: boolean }>('/app-auth/logout', { method: 'POST' });
    },
  };
}
