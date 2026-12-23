{{flutter_js}}
{{flutter_build_config}}

// Flutter downloads fonts for characters ours lack (e.g. emoji) from Google, which would see every visitor's
// address. In production our own server fetches them instead (deploy/web/Caddyfile).
const isLocalDev = location.hostname === 'localhost';
_flutter.loader.load({
  config: isLocalDev ? {} : { fontFallbackBaseUrl: '/fallback-fonts/' },
});
