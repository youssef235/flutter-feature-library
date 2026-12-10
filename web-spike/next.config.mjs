/** @type {import('next').NextConfig} */
const nextConfig = {
  // Static export: the generated site is HTML/CSS/JS on any static host, and
  // the only server-side piece is the API proxy in public/_worker.js.
  output: 'export',
  trailingSlash: true,
  images: { unoptimized: true },
};

export default nextConfig;
