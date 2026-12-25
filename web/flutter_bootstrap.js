{{flutter_js}}
{{flutter_build_config}}

// Boot directly with same-origin CanvasKit/SkWasm hosted on Cloudflare Pages
// (max-age=2592000, immutable) without waiting on deprecated service worker setup.
_flutter.loader.load({
  config: {
    canvasKitBaseUrl: 'canvaskit/',
  },
});
