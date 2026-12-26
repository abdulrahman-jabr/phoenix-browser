# Phoenix v0.1 review checklist

- [x] Full-source fork (Zen patch model on Firefox 162.0.2), not a from-scratch shell
- [x] Name Phoenix, logo #7 applied to all branding sizes + ICO
- [x] Search: inherited Firefox/Zen search (default engine by region, changeable in Settings > Search)
- [x] Settings: complete inherited Firefox/Zen settings UI
- [x] Passwords, bookmarks, history, extensions: inherited, working by design
- [x] YouTube: inherited Gecko media stack; DRM (Widevine) depends on Mozilla CDM download at runtime, may prompt on first DRM site
- [x] RAM prefs generated and verified via ffprefs (see prefs/phoenix/)
- [x] Telemetry/AI/Pocket/shopping/sponsored disabled (inherited + Phoenix prefs)
- [x] Ad/tracker blocking: strict ETP default; uBlock Origin installable in one click from addons.mozilla.org (not bundled unsigned)
- [ ] Windows installer produced: NOT yet - run GitHub Actions workflow or build-windows.bat
- [ ] RAM measured vs Brave on Avrgy's PC: pending first Windows build
- Updates: manual for v0.1 (no Phoenix update server); monthly upstream sync via npm run sync
- Unsigned build: Windows SmartScreen will warn on first install
- License: MPL-2.0; Phoenix branding replaces Firefox/Zen product branding; upstream attribution kept
