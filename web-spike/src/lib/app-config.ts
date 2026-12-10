/** The server's config for this app: its name, the features it has, its theme. */

import { serverTransport } from './app-auth';
import { siteConfig } from './config';

export type AppConfig = {
  appId: string;
  name: string;
  template: string;
  features: string[];
  theme: {
    mode?: 'light' | 'dark';
    primaryColor?: string;
    secondaryColor?: string;
    cardColor?: string;
    backgroundColor?: string;
  } | null;
};

export async function loadAppConfig(): Promise<AppConfig> {
  const transport = serverTransport();
  const raw = await transport<Partial<AppConfig>>(siteConfig.appConfigPath);
  return {
    appId: raw.appId ?? siteConfig.appId,
    name: raw.name ?? '',
    template: raw.template ?? '',
    features: raw.features ?? [],
    theme: raw.theme ?? null,
  };
}
