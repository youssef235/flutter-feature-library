'use client';

import { useEffect, useState } from 'react';
import { browserApi } from '@/lib/catalog';
import { createAuthRepository } from '../data/auth-api';
import { signedOut, type Session } from '../domain/session';

/**
 * The visitor's session, read once per page load and shared by every component
 * that asks. Signing in or out refreshes it for the whole page.
 */

const repository = createAuthRepository(browserApi());

let current: Session | null = null;
let pending: Promise<Session> | null = null;
const listeners = new Set<(session: Session) => void>();

function publish(session: Session) {
  current = session;
  listeners.forEach((listener) => listener(session));
}

export function refreshSession(): Promise<Session> {
  pending ??= repository
    .session()
    .then((session) => {
      publish(session);
      return session;
    })
    .catch(() => signedOut)
    .finally(() => {
      pending = null;
    });
  return pending;
}

/** Called after a sign-in or a sign-out so every subscriber sees it. */
export function setSession(session: Session): void {
  publish(session);
}

export function useSession(): { session: Session | null; loading: boolean } {
  const [session, setLocal] = useState<Session | null>(current);

  useEffect(() => {
    let active = true;
    listeners.add(setLocal);
    if (current) setLocal(current);
    else refreshSession().then((fresh) => active && setLocal(fresh));
    return () => {
      active = false;
      listeners.delete(setLocal);
    };
  }, []);

  return { session, loading: session === null };
}

export { repository as authRepository };
