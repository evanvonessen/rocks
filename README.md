# Rocks

Find a concert by the artist you came for, the opener you just discovered or the friend
who wants to go with you.

<p>
  <img src="Docs/ForYou.png" width="23%" alt="Local concerts in For You">
  <img src="Docs/Listen.png" width="23%" alt="An artist card with Pass and Like buttons">
  <img src="Docs/Lineup.png" width="23%" alt="A lineup with door time, venue and ticket link">
  <img src="Docs/Friends.png" width="23%" alt="A friend’s repost with an invitation to join">
</p>

## Try it on iPhone

Open `Rocks.xcodeproj` in Xcode 26.6 or later, select the **Rocks** scheme and run on an
iPhone simulator with iOS 18 or later. The simulator needs no signing team. The app opens
in guest mode with a [bundled calendar](Rocks/Resources/Schedule.json). Guest choices stay
on the device.

- Pick cities and artists in **For You**. A favorite opener can bring a show to the top.
- Browse new acts in **Discover**. Swipe right to like or left to pass in **Listen**.
- Search **Concerts** by artist, venue or city. Times use the venue’s time zone. Tap an
  address to copy it. Check the organizer’s page for current tickets and entry policies.
- Manage choices in **Profile**. With a Rocks account, add friends, repost a concert and
  let a friend know you’d go together. Bookmarks stay private.

The initial listings come from [Another Planet Entertainment](https://apeconcerts.com/calendar/).
Expired shows drop out of the calendar. The screenshots show the simulator with test accounts.

## Optional connections

Accounts, shared plans and personalized ordering require a separate Rocks service. Debug
simulator builds look for the service at `http://127.0.0.1:8765`. The service is maintained
separately. Set `ROCKS_ORIGIN` to an HTTPS origin to use a different deployment.

To test the optional Spotify connection, register `com.evanvonessen.rocks.spotify://callback`
as the redirect URI and set `SPOTIFY_CLIENT_ID` to the app’s public client ID. Playback uses
an active [Spotify Premium device](https://developer.spotify.com/documentation/web-api/reference/start-a-users-playback).
Library access requires separate consent. Spotify data stays out of Rocks recommendations.

Both settings can go in an untracked `Config/Local.xcconfig`. The empty expansion keeps
Xcode from interpreting the double slash as a comment.

```xcconfig
ROCKS_ORIGIN = https:/$()/api.example.org
SPOTIFY_CLIENT_ID = your_public_client_id
```

Omit any setting you don’t use. Never put a client secret in the app.

## Verify a change

Run `bash scripts/check.sh` from the checkout. The first run downloads the pinned SwiftLint
release and verifies its checksum. Set `SIMULATOR_ID` to pick a specific device. The
[required workflow](.github/workflows/quality.yml) checks module boundaries, lint, formatting,
package tests, an unsigned iPhone build, the privacy manifest and simulator behavior.

See [Architecture](ARCHITECTURE.md) for module responsibilities and review guidelines.
