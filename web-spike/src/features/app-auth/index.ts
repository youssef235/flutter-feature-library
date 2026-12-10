/** Public surface of the auth feature: the session type, the port, the client hook. */
export type { Session, AuthRepository, SignInInput, SignUpInput } from './domain/session';
export { signedOut } from './domain/session';
export { createAuthRepository } from './data/auth-api';
export { useSession, refreshSession } from './presentation/useSession';
export { BoldAuthPage } from './presentation/bold/BoldAuthPage';
export { BoldSignOutPage } from './presentation/bold/BoldSignOutPage';
