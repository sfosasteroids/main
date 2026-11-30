# Android apps: Waydroid with the App Support feel

Jolla's App Support runs each Android app as a Sailfish OS app of its own.
This port does the same with Waydroid and open source parts only:

- **Windows.** The Waydroid hwcomposer
  ([android_hardware_waydroid](https://github.com/sfosasteroids/android_hardware_waydroid),
  `sailfish-alien`) gives each Android task its own window. It does this
  through lipstick's public `alien_manager` protocol, so each app has its
  own cover and app-switcher entry. Android runs in its phone mode; only the
  app on top is drawn. Minimising an app brings up Android's home, so the
  app stops.
- **Launching.** [waydroid-runner](https://github.com/sfosasteroids/waydroid-runner)
  starts the session and opens apps from their Sailfish launcher icons. It
  shows a starting screen while Android boots.
- **Keyboard and system glue.**
  [waydroid-keyboard-bridge](https://github.com/sfosasteroids/waydroid-keyboard-bridge)
  on the host and [waydroid-sailfish-keyboard](https://github.com/sfosasteroids/waydroid-sailfish-keyboard)
  in Android connect the Sailfish keyboard (Maliit) to Android text fields.
  They also pass the display state (Android sleeps with the screen) and
  calls (call audio policy, mce call state).
- **Notifications** arrive as Sailfish notifications, with text, chat style
  and images.
- **Hardware.** Haptics, battery state, audio (classified by the Sailfish
  audio policy) and the camera go to the host's real devices.

The Android-side binaries are built from the repos above and shipped in
[waydroid-sailfish-overlay](https://github.com/sfosasteroids/waydroid-sailfish-overlay).

## Parity with App Support

| Area | Result |
|---|---|
| Launch from icon, cold start | OK: starting screen until Android has booted (runner 0.9.5) |
| Per-app windows, covers, switcher | OK; covers keep their own frame (snapshot for composed windows) |
| Back at root / minimise / close from switcher | OK |
| Sleep when minimised | OK (Android home, app stops) |
| Screen off / unlock | OK: app stays on top, Android sleeps, same app after unlock |
| Touch reliability | OK in 25 stress rounds; causes found fixed |
| Keyboard in text fields | OK: YouTube search, Viber, Discord (typing, Enter, autocaps, suggestions) |
| Video playback (YouTube feed, Shorts, watch page) | OK: right colours on screen and in cover; GPU 12-18 % |
| Fullscreen / rotation | OK: landscape video drawn turned in the portrait window (Sailfish model). Gap: Android's auto-rotate does not follow Sailfish's orientation lock |
| Picture-in-picture | Off (Sailfish has none); YouTube stops when left |
| Audio | OK: streams tagged (x-waydroid.stream) and classified by the Sailfish policy (media = player; calls = aliencall) |
| Calls in Android apps | Wired: audio mode -> aliencall resource + mce call state (verified by simulated mode). Not yet verified with a real Discord/Viber call |
| Vibration / haptics | OK: host RichTap vibrator bridged (effects, amplitude) |
| Battery state in Android | OK: real level and charger (health HAL) |
| Idle CPU, screen off | SystemUI spin fixed: container 217 s -> 23 s per 5 min. Freezer unavailable (kernel binder pid namespace) |
| Viber | OK: chats, Notes message sent, camera in-app works |
| Discord | OK: server list, DMs, Notes message sent, long-press menu |
| Camera in apps | OK (Viber camera, correct colours) |
| File pickers / files to and from Sailfish | OK now: ~/android_storage shared (Viber's picker was empty before) |
| Links between Android apps | OK: YouTube link opens in YouTube, its window comes up |
| Share sheet / open with | Partly: shows over the app now. Gap: Back does not close it (Android receives the key; tap outside closes) |
| Notifications | OK: text, chat style, images. Not yet re-tested: tap to open, reply (lipstick has no inline reply), dismiss sync |
| Clipboard | Not verified: Waydroid's host clipboard needs pyclip (absent); lipstick has wl_data_device and the hwcomposer binds it |
| Maps / location | Gap: no location bridge (App Support has a QtPositioning->GNSS plugin) |
| Intents to Sailfish apps (browser, mail) | Gap: links open Android apps (App Support's AlienNative* go to Sailfish apps) |
| Permissions dialogs | OK (in the app's task) |
| Performance | Smooth at 120 Hz; composed video costs about one extra GPU pass |

