# Astronomy Cycles Rhythm & Rest Estimator · ARA 3793

![demo](assets/demo.gif)

[English](README.md) · [Português](README.pt-BR.md) · [Español](README.es.md)

<img src="assets/logo.svg" width="84" align="right" alt="logo">

**Estimates rhythm over astronomy cycles: active and rest totals, active share of the day and an effort score from your own hours.** Crystal, local-first, trilingual (EN/PT/ES).

## What it does

Estimates rhythm over astronomy cycles: active and rest totals, active share of the day and an effort score from your own hours. The demo is offline and deterministic: same input, same output, every time.

- Active plus rest rarely sums to 24: the remainder is meals, transit and life.
- Rest total is the number to protect first when a schedule gets tight.
- Effort score is a planning estimate, not a medical measure.
- Sleep cycles average about 90 minutes, with wide personal variation.

![Screenshot](assets/print.png)

## Run it

You need [Crystal](https://crystal-lang.org/install/) 1.10+ (no shards, stdlib only).

```sh
make demo     # deterministic demo
make serve    # web UI + API
make check    # format, specs, demo, chart diff, build
```

Then open <http://127.0.0.1:37930> — EN by default, PT/ES in the selector (preference saved).

## Real example (deterministic demo)

Inputs (see `exemplo/entrada.json`):

- **Active hours per day** = `6.0`
- **Days** = `90.0`
- **Rest hours per day** = `8.0`
- **Intensity (1-10)** = `5.0`

Outputs:

- **Active hours total**: `540.0`
- **Rest hours total**: `720.0`
- **Active share of day (%)**: `25.0`
- **Effort score**: `120.0`

```console
$ ./bin/ara3793 demo
Astronomy Cycles Rhythm & Rest Estimator
{"agent": "ara3793", "name": "Astronomy Cycles Rhythm & Rest Estimator", "inputs": [6.0, 90.0, 8.0, 5.0], "result": [540.0, 720.0, 25.0, 120.0]}
$ ./bin/ara3793 calculate 6.0 90.0 8.0 5.0 3
```

![Headline figure by variant](assets/grafico.svg)

## API

| Route | Description |
|---|---|
| `GET /` | Trilingual web UI |
| `GET /api/health` | `{"ok":true,"agent":"ara3793","port":37930}` |
| `GET /api/demo` | Deterministic demo as JSON |
| `POST /api/calculate` | `{"a":..,"b":..,"c":..,"d":..,"variant":1}` → result JSON |

## Architecture

Single Crystal program: pure calculation core, CLI, and a stdlib `HTTP::Server` bound to `127.0.0.1` only. The trilingual page (EN default, PT, ES, preference saved in `localStorage`) is embedded in the binary; the same formula runs in the browser, the CLI and `POST /api/calculate`, and specs pin all three to the same numbers.

## Privacy

Local-first and private: no account, no cloud, no telemetry, no external requests. Your numbers never leave this machine.

## Honest limits

Planning aid, not a live clock: this agent has no calendar sync, no time-zone database and no live data - every span, cycle, offset and hour is a number you type, and the demo uses fixed dates (start day-of-year 15, hour 9) so results are deterministic offline. Date math is proleptic Gregorian-style counting for the stated model; real holidays, DST rules, historical calendars and astronomy need official sources.

## Tests

`make check` runs `crystal tool format --check`, `crystal spec` (core math, variant factor, validation, trilingual page, linked READMEs, deterministic chart), the demo, a chart diff and a clean build.

## License

MIT © 2026 allyxzs. Part of the ARA family (37xx · Time, Calendars & Cycles).
