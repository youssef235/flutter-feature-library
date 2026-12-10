/**
 * The site manifest: what the platform hands a build, and the only thing that
 * decides what this site contains.
 *
 * The shape is the platform's (`docs/contracts/site-manifest.md` in the
 * backend repo): schemaVersion, appId, name, template, components with the
 * catalogue's own entry, the effective theme, the palette, the site domain and
 * the API root. The generator writes `site-manifest.generated.json` next to
 * this file before `next build` runs; the copy committed here is the
 * experiment site's own manifest.
 *
 * The manifest is the shape, never the content: products and prices are read
 * from the API at runtime.
 */

import generated from './site-manifest.generated.json';

/** One selected component, with the catalog's own entry for it. */
export type ComponentEntry = {
  id: string;
  label?: string;
  group?: string;
  requires?: string[];
  suggests?: string[];
  /** The parts of it the owner may change; the catalog decides the list. */
  customizable?: string[] | boolean;
};

/** The theme as the manifest carries it: the app's effective colours. */
export type ManifestTheme = {
  mode?: string;
  primary?: string;
  secondary?: string;
  surface?: string;
  background?: string;
  onPrimary?: string;
  isDefault?: boolean;
};

/** The same colours in the shape `/app-config` answers with. */
export type AppTheme = {
  mode?: 'light' | 'dark';
  primaryColor?: string;
  secondaryColor?: string;
  cardColor?: string;
  backgroundColor?: string;
};

export type SiteManifest = {
  schemaVersion?: number;
  appId: string;
  name?: string;
  template?: string;
  components: ComponentEntry[];
  templateComponents?: string[];
  theme?: ManifestTheme | AppTheme | null;
  palette?: {
    name?: string;
    background?: string;
    text?: string;
    accent?: string;
    source?: string;
  } | string | null;
  site?: {
    domain?: string | null;
    verified?: boolean;
    reason?: string;
    /**
     * Generator-internal, not part of the platform's manifest: where the site's
     * routes sit. The experiment site uses '/store'; a generated site uses ''.
     */
    basePath?: string;
    /** Generator-internal: the experiment site links to its own design screens. */
    designs?: boolean;
  };
  api?: { baseUrl?: string; appConfig?: string };
  /** sha256:… over this manifest with its keys sorted, as the server computed it. */
  manifestHash?: string;
};

export const siteManifest = generated as SiteManifest;

export const componentIds: string[] = (siteManifest.components ?? []).map((entry) => entry.id);

/** Does this site contain the component, and with it the routes it owns? */
export function hasComponent(id: string): boolean {
  return componentIds.includes(id);
}

/** The app's theme in `/app-config` shape, from either shape the manifest uses. */
export function themeAsAppConfig(theme: SiteManifest['theme'] = siteManifest.theme): AppTheme | null {
  if (!theme) return null;
  const anyTheme = theme as Record<string, unknown>;
  if (typeof anyTheme.primaryColor === 'string') return theme as AppTheme;
  const manifestTheme = theme as ManifestTheme;
  return {
    mode: (manifestTheme.mode as AppTheme['mode']) ?? undefined,
    primaryColor: manifestTheme.primary,
    secondaryColor: manifestTheme.secondary,
    cardColor: manifestTheme.surface,
    backgroundColor: manifestTheme.background,
  };
}

/** The path `/app-config` answers on, with this site's app id in it. */
export function appConfigPath(): string {
  const template = siteManifest.api?.appConfig ?? '/app-config/{appId}';
  return template.replace('{appId}', encodeURIComponent(siteManifest.appId));
}
