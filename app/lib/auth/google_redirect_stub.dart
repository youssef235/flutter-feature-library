/// Off the browser there is no redirect route: the SDK signs in directly.
bool googleRedirectPreferred() => false;

void startGoogleRedirect(String clientId, String redirectUri) {}

String? takeGoogleRedirectToken() => null;

String? takeGoogleRedirectError() => null;
