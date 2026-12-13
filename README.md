# Surgam Capital

Flutter investor app. It uses the Surgam Capital REST API (`/api/v1`), which
lives in its own repository, `surgamcapital-api`. The Spring Boot code under
`backend/` is an earlier backend that the app no longer uses; see
[backend/README.md](./backend/README.md) for it.

## Flutter app

After sign-in, the app opens the Portfolio once KYC is complete, otherwise the
investor home, which shows the next KYC step.

Start the API first (see its README; it listens on `http://localhost:3000`).
Then, from this repository:

```bash
flutter pub get
./run-app
```

`run-app` serves the web app at `http://localhost:8081` and opens it in a
browser. Use that exact address: the API accepts web requests from
`http://localhost:8081` only, not from `127.0.0.1` or another port. The
launcher stops if the port is in use, so that it shows logs for the server it
starts. Press `Ctrl+C` to stop it.

| Variable | Default | Use |
| --- | --- | --- |
| `API_BASE_URL` | `http://localhost:3000` | Another API address |
| `FLUTTER_BIN` | `flutter` on the `PATH` | Another Flutter executable |
| `OPEN_WINDOWS` | `true` | `false` starts only the server |
| `PORT` | `8081` | Needs the new origin in the API's `WEB_APP_ORIGINS` |

In local development the API stands in for outside services: verification codes
are printed in its console, and the Aadhaar code for KYC is `123456`.

## Calculators

The public **Calculators** section is available from the landing page and the
shared responsive navigation without login. It includes goal projections,
monthly SIP (including target and annual step-up modes), and lumpsum
calculations. SIPs use a nominal annual return divided by 12 with end-of-month
contributions; lumpsum projections compound annually. Calculator results are
illustrative, not promises.

## Mock modes

For a UI preview without the backend, opt into mock authentication:

```bash
flutter run -d web-server --web-port 8082 --dart-define=AUTH_MODE=mock --dart-define=AMFI_SAMPLE_MODE=true
```

In mock mode, use any non-empty username and password, then any six-digit OTP.
Onboarding, goals, orders, education and Sakhi also use local mocks, which live
in memory and reset when the app restarts. Portfolio, profile, bank account,
mandate, nominee and public information pages have no mock and need the API.
This is for local previews only; the default is the real API.

For a no-login mutual-fund preview using a saved sample from AMFI's official
daily NAV report, use the bundled catalog. To build an installable APK with
this offline data:

```bash
flutter build apk --dart-define=AMFI_SAMPLE_MODE=true
```

The APK includes separate readable files in `assets/data/fund_catalog/` for
Equity, Debt, Hybrid, Other, and SIF. The catalog contains 103 captured
schemes, one per AMFI category section, with explicit browse group and
subcategory fields. It is not a complete list of available funds: for example,
the captured Large Cap subcategory contains only the two examples present in
the snapshot. SIF has no records in this capture. NAV dates and source are
shown in the app; the snapshot is not live and does not include NAV history or
performance. Refresh the files and rebuild to distribute newer local data.

## Design system and responsive UX

The Flutter app uses a shared Surgam Capital visual system: Inter typography,
navy (`#142B45`) and emerald (`#168568`) brand colours, neutral surfaces,
consistent form/button/card treatments, and responsive navigation. Compact
layouts use bottom navigation; wide layouts use a left navigation rail.
Landing, authentication, investor home, onboarding, education, and mutual-fund
research screens share these styles and reusable financial metrics, source
notes, and status treatments. Authentication and onboarding use focused,
single-task layouts rather than the primary research navigation. This is a
presentation-layer change.

## Portfolio and investing

Portfolio, holdings, SIPs, orders, transactions, allocation and tax reports come
from the API. An order is only an instruction: holdings and transactions appear
once the exchange allots units. Values the API does not know yet, such as XIRR
in the first weeks, show as a dash.

Investing needs completed KYC. A SIP also needs an active mandate, and a lump sum
a verified bank account; both are set up from the investor home, with nominees.
Every order is confirmed with an OTP. The funds for a goal show only after the
advisor has set its plan.

## API address

The default API address is `http://localhost:3000`. Override it for the target
environment:

```bash
# Android emulator talking to a backend on the host machine
flutter run --dart-define=API_BASE_URL=http://10.0.2.2:3000

# iOS simulator or local web development
flutter run --dart-define=API_BASE_URL=http://localhost:3000
```

Physical devices need a reachable host/LAN address and an HTTPS endpoint for
production. Android cleartext access is enabled only in the debug manifest;
iOS allows local networking only. Release builds refuse an HTTP address; give
the deployed HTTPS API origin at build time:

```bash
flutter build apk --dart-define=API_BASE_URL=https://api.example.com
```

## Mutual fund discovery and research

Read-only scheme discovery, scheme details and comparison are public and do
not require login. Personal watchlists and investor account functions still
require login. The AMFI sample preview includes a small dated snapshot only.
Fund information is research, not investment advice. "Core Pick" marks the funds
the advisor has chosen.

Do not treat the bundled snapshot as live or as a production data feed.
Mock/demo scheme and NAV fixtures are synthetic and must not be treated as
real market data. See [docs/mutual-fund-discovery.md](./docs/mutual-fund-discovery.md)
for routes, APIs, data model, performance methodology, and provider limitations.

Explore has a search field at each browse level and compact option tiles for
Mutual Funds, Insurance, and FD/RD; Insurance and FD/RD are marked Coming soon.
Search from Explore covers the catalog, while searches within a fund group or
subcategory stay in that scope. Featured scheme examples appear on Explore and
the category screens; they come from the available catalog and are not
popularity-ranked or sponsored. Tiles share the compact style used by the Goal
planning options.

Mutual Funds groups schemes under Equity, Debt, Hybrid, SIF, and Other. Equity
has Large Cap, Mid Cap, Small Cap, Multi Cap, Flexi Cap, Large & Mid Cap, ELSS,
Index, and Other Equity subcategories. Debt, Hybrid, and SIF are marked Coming
soon in the current browse flow; Gold and International are grouped under
Other. These labels organize the captured sample and do not represent current
portfolio holdings or constituent exposure.

## Tests and checks

```bash
dart format lib test
flutter analyze
flutter test
```

The Flutter code uses a feature-first layout under `lib/features/`. Widget tests
replace every API repository with `testOverrides()` from `test/support/fakes.dart`.

## Current limitations

- The API's SMS, KYC, bank, mandate, payment and exchange providers are stand-ins
  until real ones are connected; no real orders are placed.
- No production readiness or security audit is implied. Review and test before
  use with real investors or personal data.
