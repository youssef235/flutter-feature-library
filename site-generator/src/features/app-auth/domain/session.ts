/** Who the visitor is, as the site's own session endpoint reports it. */

export type Session = {
  signedIn: boolean;
  userId: string | null;
  email: string | null;
  displayName: string | null;
};

export const signedOut: Session = { signedIn: false, userId: null, email: null, displayName: null };

export type SignInInput = { email: string; password: string };
export type SignUpInput = { displayName: string; email: string; password: string };

/** The session port. Presentation depends on this, never on a URL. */
export type AuthRepository = {
  session(): Promise<Session>;
  signIn(input: SignInInput): Promise<Session>;
  signUp(input: SignUpInput): Promise<Session>;
  signOut(): Promise<void>;
};
