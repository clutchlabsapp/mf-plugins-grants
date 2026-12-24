# Testing Grant Tracking

These tests use the plugin in a real MissionFlow, through its screens, as staff
would. Each scenario gets a new MissionFlow of its own, so scenarios can't
affect each other.

## Running the tests

You need [Docker](https://docs.docker.com/get-docker/), running, and Node.js 22
or newer. In this folder:

```sh
npm install
npx playwright install chromium   # the first time
npm test
```

The first run takes a few minutes, because it downloads MissionFlow and builds
a tool. Later runs take about half a minute.

To run some of the tests, give part of a scenario's name:

```sh
npm test -- -g "report deadline"
```

When a scenario fails, `npx playwright show-report` shows a screenshot, each
step, and MissionFlow's own log.

## Choosing which MissionFlow to test with

The tests use `clutchlabsapp/mission-flow:prerelease`, the newest pre-release.
Docker keeps the copy it downloaded first, so get the newest before you test:

```sh
docker pull clutchlabsapp/mission-flow:prerelease
```

To test with another, name its image:

```sh
MF_IMAGE=clutchlabsapp/mission-flow:v2026.12.22-rc7 npm test
```

It must be at least the `minMissionFlowVersion` in the plugin's manifest.

If you built the image yourself from a commit that isn't on GitHub, also set
`MF_COMMIT` to the nearest commit that is. The tool that installs the plugin is
built from it.

## What's in this folder

| File | What it does |
| --- | --- |
| `features/` | The tests, in plain English. One file for each part of the plugin |
| `steps/mission-flow.ts` | What each sentence does. They suit any plugin |
| `harness/build-image.ts`, `Dockerfile` | Make a MissionFlow image with the plugin installed, turned off |
| `harness/fixtures.ts` | Starts a container from that image for each scenario, and removes it after |
| `harness/plugin.ts` | Reads the plugin's `id` and name from its manifest |
| `harness/authenticator.ts` | Makes the sign-in codes an administrator's phone would |

The tests use the same tools as MissionFlow's own:
[Playwright](https://playwright.dev) works the browser, and
[playwright-bdd](https://github.com/vitalets/playwright-bdd) reads the
sentences.

## Using these tests for your own plugin

1. Copy this folder into your plugin's repository, beside
   `mission-flow-plugin.json`, and keep the name `tests`.
2. Change `name` and `description` in `package.json`.
3. Replace the files in `features/` with your own.
4. If you need a sentence that isn't there, add it to a new file in `steps/`.
   Leave `steps/mission-flow.ts` as it is, so you can copy in a newer one later.

Cells such as `in 20 days` and `10 days ago` become dates. Sentences about
records take an object's API name without your plugin's `id`, starting with a
capital: `Grant` is `grants__grant`, and `SiteVisit` would be
`grants__siteVisit`.
