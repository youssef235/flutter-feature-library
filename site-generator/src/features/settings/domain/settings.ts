/** The visitor's preferences, as the app's own settings endpoint carries them. */

export type Settings = {
  userId: string;
  themeMode: 'light' | 'dark' | 'system' | string;
  language: string;
  notificationsEnabled: boolean;
};

export type SettingsRepository = {
  get(userId: string): Promise<Settings>;
  update(userId: string, settings: Omit<Settings, 'userId'>): Promise<Settings>;
};
