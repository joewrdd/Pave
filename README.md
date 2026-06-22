<!-- ░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░ -->

<div align="center">

<img src="docs/hero.svg" alt="Pave — your AI reading companion" width="100%" />

<br/>

<p>
  <img src="https://img.shields.io/badge/Flutter-3.7+-000000?style=for-the-badge&logo=flutter&logoColor=FAFF69&labelColor=000000" alt="Flutter" />
  <img src="https://img.shields.io/badge/Dart-3.7-000000?style=for-the-badge&logo=dart&logoColor=FAFF69&labelColor=000000" alt="Dart" />
  <img src="https://img.shields.io/badge/iOS_18+-000000?style=for-the-badge&logo=apple&logoColor=FAFF69&labelColor=000000" alt="iOS 18+" />
  <img src="https://img.shields.io/badge/Android_24+-000000?style=for-the-badge&logo=android&logoColor=FAFF69&labelColor=000000" alt="Android 24+" />
</p>
<p>
  <img src="https://img.shields.io/badge/state-GetX-FAFF69?style=flat-square&labelColor=000000" alt="GetX" />
  <img src="https://img.shields.io/badge/catalog-Open_Library-FAFF69?style=flat-square&labelColor=000000" alt="Open Library" />
  <img src="https://img.shields.io/badge/data-local--first-19E3B1?style=flat-square&labelColor=000000" alt="Local-first" />
  <img src="https://img.shields.io/badge/theme-dark_only-8B5CF6?style=flat-square&labelColor=000000" alt="Dark only" />
  <img src="https://img.shields.io/badge/license-MIT-FAFF69?style=flat-square&labelColor=000000" alt="MIT" />
</p>

<h3><em>A book lives in the dark until the right reader finds it. Pave is the light.</em></h3>

</div>

<img src="docs/divider.svg" width="100%" alt="" />

## Enter the world of Pave

**Pave** is a premium, AI-native book companion. It doesn't hand you a search box and wish you luck — it gives you a **living companion** that learns how *you* read, paints every discovery in the color of its cover, and grows a one-of-a-kind **reading identity** that is yours alone.

Open the app and you're greeted by your companion. Ask it for *"a short book on discipline"* or *"something like Atomic Habits, but cozier"* and it answers in plain language, with real books, real reasons, and a single tap to save. The more you read, the sharper it sees you — until your taste resolves into your **Reader DNA**: a generative signature and a named archetype that no one else has.

Everything you are — your shelf, your taste, your DNA — lives **on your device**. Pave reads the world's open catalog; it never sells you back to it.

<img src="docs/divider.svg" width="100%" alt="" />

## What's inside

<table>
<tr>
<td width="50%" valign="top">

### Ask Pave
A conversational companion that turns a feeling into a reading list. Keyword and intent matching map *"dark fantasy"* or *"calm, slow read"* to real recommendations — each with a reason, a cover, and Save / Preview / Details / *More like this*.

### Reader DNA
A generative taste signature, unique to you. Pave reads your saved books and chosen moods, distills them into facets, and paints a neon bloom + a named archetype — **The Systems Builder**, **The Shadowwalker**, **The Hearthkeeper** — that evolves as your shelf grows.

### Mood &amp; Genre Discovery
An editorial, magazine-style Discover surface. Pick a mood and watch the companion react; rails of trending, top-rated, and subject-curated books bloom into view.

</td>
<td width="50%" valign="top">

### Immersive Book Details
Every book wears its own cover. Pave extracts the dominant color of the artwork and fades it into the canvas, glows the cover in its own hue, and floats it above an iOS-style progressive blur.

### Smart Search
Open Library search with an AI intent handoff — when a query is really a *vibe*, Pave offers to take a swing at it in chat. Recent searches, genre and mood filters, all kept locally.

### Local-first &amp; private
No user backend. Your library, preferences, and Reader DNA are stored on-device. An account is simply the key that unlocks saving and your profile — the data never leaves your phone.

</td>
</tr>
</table>

<img src="docs/divider.svg" width="100%" alt="" />

## Your Reader DNA

<div align="center">
  <img src="docs/reader-dna.svg" alt="Reader DNA — a generative taste signature" width="86%" />
</div>

Your DNA is computed entirely from local signals — saved-book categories, favorite genres, and reading moods — folded into a weighted set of **facets**. The dominant facets choose your **archetype** and the hues that paint your signature; a deterministic seed gives every reader a shape no one else has. It starts blurred and *comes into focus* as Pave gets to know you.

```mermaid
%%{init: {'theme':'base','themeVariables':{'primaryColor':'#0d0d0d','primaryBorderColor':'#FAFF69','primaryTextColor':'#e8e8e8','lineColor':'#FAFF69','fontFamily':'Helvetica'}}}%%
flowchart LR
    A[Saved books] --> D{Taste engine}
    B[Favorite genres] --> D
    C[Reading moods] --> D
    D --> E[Weighted facets]
    E --> F[Archetype + tagline]
    E --> G[Generative signature]
    F --> H([Your Reader DNA])
    G --> H
```

<img src="docs/divider.svg" width="100%" alt="" />

## Design system

Pave is built on a faithful, dark-only design language: **pure black canvas, neon-volt accent, forest-green CTA, charcoal borders** — with a reserved *bloom* palette that the AI and emotional surfaces are allowed to glow into.

<div align="center">
  <img src="docs/palette.svg" alt="Pave color palette" width="92%" />
</div>

- **Token-driven** — every color, space, radius, shadow, blur, and motion value flows through theme tokens. No literals.
- **Custom iconography** — the companion avatar, the brand glyphs, and the neon icon set are all hand-drawn with `CustomPainter`. No icon font for the product surface.
- **Tier-aware** — typography and layout scale across six responsive tiers from compact phones to tablets.

<img src="docs/divider.svg" width="100%" alt="" />

## Architecture

A clean, layered architecture: screens stay dumb, controllers orchestrate, repositories own the data, and the network never leaks raw errors upward.

```mermaid
%%{init: {'theme':'base','themeVariables':{'primaryColor':'#0d0d0d','primaryBorderColor':'#FAFF69','primaryTextColor':'#e8e8e8','lineColor':'#8B5CF6','clusterBkg':'#070707','clusterBorder':'#222','fontFamily':'Helvetica'}}}%%
flowchart TD
    subgraph UI[" Presentation "]
        S[Screens and Widgets] --> C[Controllers<br/>BaseController + mixins]
    end
    subgraph DOMAIN[" Data "]
        C --> R[Repositories]
        R --> OL[(Open Library<br/>public catalog)]
        R --> LS[(On-device storage<br/>Hive CE · KV)]
    end
    C -. reactive state .-> S
```

**Boot sequence** — deterministic, fail-soft startup:

```mermaid
%%{init: {'theme':'base','themeVariables':{'primaryColor':'#0d0d0d','primaryBorderColor':'#FAFF69','primaryTextColor':'#e8e8e8','lineColor':'#FAFF69','fontFamily':'Helvetica'}}}%%
flowchart LR
    M[main] --> L[Logger] --> CFG[AppConfig] --> EH[ErrorHandler] --> ST[Local storage] --> DI[Infra + Domain DI] --> APP([runApp])
```

**The HTTP pipeline** — every request flows through a composable interceptor chain:

```mermaid
%%{init: {'theme':'base','themeVariables':{'primaryColor':'#0d0d0d','primaryBorderColor':'#19E3B1','primaryTextColor':'#e8e8e8','lineColor':'#19E3B1','fontFamily':'Helvetica'}}}%%
flowchart LR
    Q[Request] --> D[Dedup] --> A[Auth token] --> C[Cache] --> RF[Refresh] --> RT[Retry] --> N((Open Library))
    N --> P[Typed parse] --> X[AppException mapping] --> UI[userMessage]
```

<img src="docs/divider.svg" width="100%" alt="" />

## The journey

From the very first launch, the path is yours to choose — sign in, or wander in as a guest.

```mermaid
%%{init: {'theme':'base','themeVariables':{'primaryColor':'#0d0d0d','primaryBorderColor':'#FAFF69','primaryTextColor':'#e8e8e8','lineColor':'#FAFF69','fontFamily':'Helvetica'}}}%%
flowchart TD
    W[Welcome] -->|Apple · Google · Email| HOME[Home]
    W -->|Continue as guest| ON[Onboarding] --> HOME
    HOME <--> DIS[Discover]
    HOME <--> SE[Search]
    HOME --> CH[Ask Pave · Chat]
    DIS --> BD[Book details]
    SE --> BD
    CH --> BD
    BD -->|Save| G{Signed in?}
    G -->|Yes| SH[Your shelf]
    G -->|No| W
    HOME --> PR[Profile · Reader DNA]
```

<img src="docs/divider.svg" width="100%" alt="" />

## Tech stack

| Layer | Choice |
|---|---|
| **Framework** | Flutter · Dart 3.7 |
| **State · DI · Routing** | GetX |
| **Networking** | Dio with a dedup → auth → cache → refresh → retry interceptor chain |
| **Local storage** | Hive CE (object cache) · key-value prefs |
| **Catalog** | Open Library (no key, no tracking) |
| **Motion & effects** | `flutter_animate` · progressive blur · `palette_generator` for cover-color extraction |
| **Identity** | Bespoke `CustomPainter` avatar, brand glyphs, and icon set |
| **Errors** | Typed `AppException` hierarchy · four-tier global capture (Flutter / Platform / Isolate / Zone) |

<img src="docs/divider.svg" width="100%" alt="" />

## Project structure

```
lib/
├─ config/            App config, build flavors, brand tokens
├─ bin/               Dependency injection (infra + domain bindings)
├─ data/
│  ├─ models/         Books, chat, recommendations, preferences, profile
│  ├─ repositories/   Open Library + local: saved books, prefs, chat, profile, auth
│  ├─ seed/           Curated books, genres, moods
│  └─ shared/         BaseController + composable mixins, session manager
├─ ui/
│  ├─ home/ discover/ search/ chat/ books/ profile/   Feature modules
│  ├─ auth/           Welcome, email/OTP
│  ├─ navigation/     Custom bottom nav with sliding pill
│  └─ shared/         Avatar, glass, painters, icons, primitives
└─ utils/theme/       Token tables: colors, type, spacing, radii, gradients, glows, motion
```

<img src="docs/divider.svg" width="100%" alt="" />

## Getting started

```bash
# 1. Install dependencies
flutter pub get

# 2. Run on a device or simulator (iOS 18+ / Android API 24+)
flutter run

# 3. Analyze
flutter analyze
```

> Pave runs fully offline — no server required. Reading data comes from Open Library's public catalog; all of your personal data stays on the device.

**Regenerate the launcher icon** (rendered from the actual companion avatar):

```bash
flutter test test/dev/app_icon_capture_test.dart   # render the source art
dart run flutter_launcher_icons                     # write iOS + Android icons
```

<img src="docs/divider.svg" width="100%" alt="" />

## Roadmap

- [x] Design system &amp; shared visual primitives
- [x] Navigation, routing &amp; guest-first entry
- [x] Data models &amp; repositories (Open Library + local)
- [x] Animated onboarding
- [x] Home feed with reactive companion
- [x] Ask Pave — conversational recommendations
- [x] Discover — editorial mood &amp; genre surface
- [x] Search with AI intent handoff
- [x] Book details with cover-color immersion
- [x] Profile — Reader DNA, archetype &amp; account
- [ ] Final polish — responsive sweep, accessibility &amp; reward moments

<img src="docs/divider.svg" width="100%" alt="" />

<div align="center">

<img src="assets/icon/app_icon.png" width="72" alt="Pave" />

**Pave** · _read in the dark, beautifully._

<sub>Catalog data courtesy of <a href="https://openlibrary.org">Open Library</a>. Your taste is your own.</sub>

</div>
