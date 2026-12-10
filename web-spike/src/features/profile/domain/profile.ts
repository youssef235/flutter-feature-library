/** The signed-in person's profile, as the app's own profile endpoint carries it. */

export type Profile = {
  id: string;
  displayName: string;
  email: string;
  phone: string | null;
  bio: string | null;
  avatarUrl: string | null;
};

export type ProfileUpdate = {
  displayName: string;
  email?: string;
  phone?: string;
  bio?: string;
  avatarUrl?: string;
};

export type ProfileRepository = {
  get(userId: string): Promise<Profile>;
  update(userId: string, changes: ProfileUpdate): Promise<Profile>;
};
