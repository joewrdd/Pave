# Pave AI Book Recommender Build Prompt

You are building the Pave product inside the existing Pave Flutter template.

Pave is currently a domain-empty enterprise Flutter app generated from `starter_cli` and `flutter_core`. It already includes the infrastructure, data, auth, controller, session, HTTP, error, cache, dependency injection, routing, and token-based design system.

Do not rebuild the template.
Do not replace the architecture.
Do not flatten the app into basic demo screens.

Build Pave as a premium animated AI-native book recommender app inside the existing template.

The product name is Pave.

## Product concept

Pave is an AI book discovery app.

It combines:

- AI chat
- AI recommender
- Personalized book discovery
- Animated onboarding
- Rich Home feed
- Discover
- Search
- Profile
- Book Details
- Saved Books
- Reading preferences

Pave helps users find books based on:

- Mood
- Taste
- Genre
- Budget
- Reading goals
- Curiosity
- Reading intent
- Similar books
- Favorite authors
- Current mental state

The app should feel alive, premium, colorful, animated, polished, intelligent, expressive, and emotionally engaging.

Think of the product like an Apple-level consumer AI app focused on books.

It should not feel like:

- A static book catalog
- A basic chatbot
- A generic Flutter template
- A plain list app
- A simple CRUD app
- A flat icon-based app
- A single-color illustration pack

## Design spec placeholder

Paste the design spec here before coding:

# Design System: ClickHouse

## 1. Visual Theme & Atmosphere

ClickHouse's interface is a high-performance cockpit rendered in acid yellow-green on obsidian black — a design that screams "speed" before you read a single word. The entire experience lives in darkness: pure black backgrounds `#000000`) with dark charcoal cards `#414141` borders) creating a terminal-grade aesthetic where the only chromatic interruption is the signature neon yellow-green `#faff69`) that slashes across CTAs, borders, and highlighted moments like a highlighter pen on a dark console.

The typography is aggressively heavy — Inter at weight 900 (Black) for the hero headline at 96px creates text blocks that feel like they have physical mass. This "database for AI" site communicates raw power through visual weight: thick type, high-contrast neon accents, and performance stats displayed as oversized numbers. There's nothing subtle about ClickHouse's design, and that's entirely the point — it mirrors the product's promise of extreme speed and performance.

What makes ClickHouse distinctive is the electrifying tension between the near-black canvas and the neon yellow-green accent. This color combination `#faff69` on `#000000`) creates one of the highest-contrast pairings in any tech brand, making every CTA button, every highlighted card, and every accent border impossible to miss. Supporting this is a forest green `#166534`) for secondary CTAs that adds depth to the action hierarchy without competing with the neon.

**Key Characteristics:**

- Pure black canvas (#000000) with neon yellow-green (#faff69) accent — maximum contrast

- Extra-heavy display typography: Inter at weight 900 (Black) up to 96px

- Dark charcoal card system with #414141 borders at 80% opacity

- Forest green (#166534) secondary CTA buttons

- Performance stats as oversized display numbers

- Uppercase labels with wide letter-spacing (1.4px) for navigation structure

- Active/pressed state shifts text to pale yellow (#f4f692)

- All links hover to neon yellow-green — unified interactive signal

- Inset shadows on select elements creating "pressed into the surface" depth

## 2. Color Palette & Roles

### Primary

- **Neon Volt** `#faff69`): The signature brand color — a vivid acid yellow-green that's the sole chromatic accent on the black canvas. Used for primary CTAs, accent borders, link hovers, and highlighted moments.

- **Forest Green** `#166534`): Secondary CTA color — a deep, saturated green for "Get Started" and primary action buttons that need distinction from the neon.

- **Dark Forest** `#14572f`): A darker green variant for borders and secondary accents.

### Secondary & Accent

- **Pale Yellow** `#f4f692`): Active/pressed state text color — a softer, more muted version of Neon Volt for state feedback.

- **Border Olive** `#4f5100`): A dark olive-yellow for ghost button borders — the neon's muted sibling.

- **Olive Dark** `#161600`): The darkest neon-tinted color for subtle brand text.

### Surface & Background

- **Pure Black** `#000000`): The primary page background — absolute black for maximum contrast.

- **Near Black** `#141414`): Button backgrounds and slightly elevated dark surfaces.

- **Charcoal** `#414141`): The primary border color at 80% opacity — the workhorse for card and container containment.

- **Deep Charcoal** `#343434`): Darker border variant for subtle division lines.

- **Hover Gray** `#3a3a3a`): Button hover state background — slightly lighter than Near Black.

### Neutrals & Text

- **Pure White** `#ffffff`): Primary text on dark surfaces.

- **Silver** `#a0a0a0`): Secondary body text and muted content.

- **Mid Gray** `#585858` at 28%): Subtle gray overlay for depth effects.

- **Border Gray** `#e5e7eb`): Light border variant (used in rare light contexts).

### Gradient System

- **None in the traditional sense.** ClickHouse uses flat color blocks and high-contrast borders. The "gradient" is the contrast itself — neon yellow-green against pure black creates a visual intensity that gradients would dilute.

## 3. Typography Rules

### Font Family

- **Primary**: `Inter` (Next.js optimized variant `__Inter_d1b8ee`)

- **Secondary Display**: `Basier` `__basier_a58b65`), with fallbacks: `Arial, Helvetica`

- **Code**: `Inconsolata` `__Inconsolata_a25f62`)

### Hierarchy

| Role | Font | Size | Weight | Line Height | Letter Spacing | Notes |

|------|------|------|--------|-------------|----------------|-------|

| Display Mega | Inter | 96px (6rem) | 900 | 1.00 (tight) | normal | Maximum impact, extra-heavy |

| Display / Hero | Inter | 72px (4.5rem) | 700 | 1.00 (tight) | normal | Section hero titles |

| Feature Heading | Basier | 36px (2.25rem) | 600 | 1.30 (tight) | normal | Feature section anchors |

| Sub-heading | Inter / Basier | 24px (1.5rem) | 600–700 | 1.17–1.38 | normal | Card headings |

| Feature Title | Inter / Basier | 20px (1.25rem) | 600–700 | 1.40 | normal | Small feature titles |

| Body Large | Inter | 18px (1.13rem) | 400–700 | 1.56 | normal | Intro paragraphs, button text |

| Body / Button | Inter | 16px (1rem) | 400–700 | 1.50 | normal | Standard body, nav, buttons |

| Caption | Inter | 14px (0.88rem) | 400–700 | 1.43 | normal | Metadata, descriptions, links |

| Uppercase Label | Inter | 14px (0.88rem) | 600 | 1.43 | 1.4px | Section overlines, wide-tracked |

| Code | Inconsolata | 16px (1rem) | 600 | 1.50 | normal | Code blocks, commands |

| Small | Inter | 12px (0.75rem) | 500 | 1.33 | normal | Smallest text |

| Micro | Inter | 11.2px (0.7rem) | 500 | 1.79 (relaxed) | normal | Tags, tiny labels |

### Principles

- **Weight 900 is the weapon**: The display headline uses Inter Black (900) — a weight most sites never touch. Combined with 96px size, this creates text with a physical, almost architectural presence.

- **Full weight spectrum**: The system uses 400, 500, 600, 700, and 900 — covering the full gamut. Weight IS hierarchy.

- **Uppercase with maximum tracking**: Section overlines use 1.4px letter-spacing — wider than most systems — creating bold structural labels that stand out against the dense dark background.

- **Dual sans-serif**: Inter handles display and body; Basier handles feature section headings at 600 weight. This creates a subtle personality shift between "data/performance" (Inter) and "product/feature" (Basier) contexts.

## 4. Component Stylings

### Buttons

**Neon Primary**

- Background: Neon Volt `#faff69`)

- Text: Near Black `#151515`)

- Padding: 0px 16px

- Radius: sharp (4px)

- Border: `1px solid #faff69`

- Hover: background shifts to dark `rgb(29, 29, 29)`), text stays

- Active: text shifts to Pale Yellow `#f4f692`)

- The eye-catching CTA — neon on black

**Dark Solid**

- Background: Near Black `#141414`)

- Text: Pure White `#ffffff`)

- Padding: 12px 16px

- Radius: 4px or 8px

- Border: `1px solid #141414`

- Hover: bg shifts to Hover Gray `#3a3a3a`), text to 80% opacity

- Active: text to Pale Yellow

- The standard action button

**Forest Green**

- Background: Forest Green `#166534`)

- Text: Pure White `#ffffff`)

- Padding: 12px 16px

- Border: `1px solid #141414`

- Hover: same dark shift

- Active: Pale Yellow text

- The "Get Started" / primary conversion button

**Ghost / Outlined**

- Background: transparent

- Text: Pure White `#ffffff`)

- Padding: 0px 32px

- Radius: 4px

- Border: `1px solid #4f5100` (olive-tinted)

- Hover: dark bg shift

- Active: Pale Yellow text

- Secondary actions with neon-tinted border

**Pill Toggle**

- Background: transparent

- Radius: pill (9999px)

- Used for toggle/switch elements

### Cards & Containers

- Background: transparent or Near Black

- Border: `1px solid rgba(65, 65, 65, 0.8)` — the signature charcoal containment

- Radius: 4px (small elements) or 8px (cards, containers)

- Shadow Level 1: subtle `rgba(0,0,0,0.1) 0px 1px 3px, rgba(0,0,0,0.1) 0px 1px 2px -1px`)

- Shadow Level 2: medium `rgba(0,0,0,0.1) 0px 10px 15px -3px, rgba(0,0,0,0.1) 0px 4px 6px -4px`)

- Shadow Level 3: inset `rgba(0,0,0,0.06) 0px 4px 4px, rgba(0,0,0,0.14) 0px 4px 25px inset`) — the "pressed" effect

- Neon-highlighted cards: selected/active cards get neon yellow-green border or accent

### Navigation

- Dark nav on black background

- Logo: ClickHouse wordmark + icon in yellow/neon

- Links: white text, hover to Neon Volt (#faff69)

- CTA: Neon Volt button or Forest Green button

- Uppercase labels for categories

### Distinctive Components

**Performance Stats**

- Oversized numbers (72px+, weight 700–900)

- Brief descriptions beneath

- High-contrast neon accents on key metrics

- The primary visual proof of performance claims

**Neon-Highlighted Card**

- Standard dark card with neon yellow-green border highlight

- Creates "selected" or "featured" treatment

- The accent border makes the card pop against the dark canvas

**Code Blocks**

- Dark surface with Inconsolata at weight 600

- Neon and white syntax highlighting

- Terminal-like aesthetic

**Trust Bar**

- Company logos on dark background

- Monochrome/white logo treatment

- Horizontal layout

## 5. Layout Principles

### Spacing System

- Base unit: 8px

- Scale: 2px, 6px, 7px, 8px, 10px, 12px, 16px, 20px, 24px, 25px, 32px, 40px, 44px, 48px, 64px

- Button padding: 12px 16px (standard), 0px 16px (compact), 0px 32px (wide ghost)

- Section vertical spacing: generous (48–64px)

### Grid & Container

- Max container width: up to 2200px (extra-wide) with responsive scaling

- Hero: full-width dark with massive typography

- Feature sections: multi-column card grids with dark borders

- Stats: horizontal metric bar

- Full-dark page — no light sections

### Whitespace Philosophy

- **Dark void as canvas**: The pure black background provides infinite depth — elements float in darkness.

- **Dense information**: Feature cards and stats are packed with data, reflecting the database product's performance focus.

- **Neon highlights as wayfinding**: Yellow-green accents guide the eye through the dark interface like runway lights.

### Border Radius Scale

- Sharp (4px): Buttons, badges, small elements, code blocks

- Comfortable (8px): Cards, containers, dividers

- Pill (9999px): Toggle buttons, status indicators

## 6. Depth & Elevation

| Level | Treatment | Use |

|-------|-----------|-----|

| Flat (Level 0) | No shadow | Black background, text blocks |

| Bordered (Level 1) | `1px solid rgba(65,65,65,0.8)` | Standard cards, containers |

| Subtle (Level 2) | `0px 1px 3px rgba(0,0,0,0.1)` | Subtle card lift |

| Elevated (Level 3) | `0px 10px 15px -3px rgba(0,0,0,0.1)` | Feature cards, hover states |

| Pressed/Inset (Level 4) | `0px 4px 25px rgba(0,0,0,0.14) inset` | Active/pressed elements — "sunk into the surface" |

| Neon Highlight (Level 5) | Neon Volt border `#faff69`) | Featured/selected cards, maximum emphasis |

**Shadow Philosophy**: ClickHouse uses shadows on a black canvas, where they're barely visible — they exist more for subtle dimensionality than obvious elevation. The most distinctive depth mechanism is the **inset shadow** (Level 4), which creates a "pressed into the surface" effect unique to ClickHouse. The neon border highlight (Level 5) is the primary attention-getting depth mechanism.

## 7. Do's and Don'ts

### Do

- Use Neon Volt (#faff69) as the sole chromatic accent — it must pop against pure black

- Use Inter at weight 900 for hero display text — the extreme weight IS the personality

- Keep everything on pure black (#000000) — never use dark gray as the page background

- Use charcoal borders (rgba(65,65,65,0.8)) for all card containment

- Apply Forest Green (#166534) for primary CTA buttons — distinct from neon for action hierarchy

- Show performance stats as oversized display numbers — it's the core visual argument

- Use uppercase with wide letter-spacing (1.4px) for section labels

- Apply Pale Yellow (#f4f692) for active/pressed text states

- Link hovers should ALWAYS shift to Neon Volt — unified interactive feedback

### Don't

- Don't introduce additional colors — the palette is strictly black, neon, green, and gray

- Don't use the neon as a background fill — it's an accent and border color only (except on CTA buttons)

- Don't reduce display weight below 700 — heavy weight is core to the personality

- Don't use light/white backgrounds anywhere — the entire experience is dark

- Don't round corners beyond 8px — the sharp geometry reflects database precision

- Don't use soft/diffused shadows on black — they're invisible. Use border-based depth instead

- Don't skip the inset shadow on active states — the "pressed" effect is distinctive

- Don't use warm neutrals — all grays are perfectly neutral

## 8. Responsive Behavior

### Breakpoints

| Name | Width | Key Changes |

|------|-------|-------------|

| Mobile | <640px | Single column, stacked cards |

| Small Tablet | 640–768px | Minor adjustments |

| Tablet | 768–1024px | 2-column grids |

| Desktop | 1024–1280px | Standard layout |

| Large Desktop | 1280–1536px | Expanded content |

| Ultra-wide | 1536–2200px | Maximum container width |

### Touch Targets

- Buttons with 12px 16px padding minimum

- Card surfaces as touch targets

- Adequate nav link spacing

### Collapsing Strategy

- **Hero text**: 96px → 72px → 48px → 36px

- **Feature grids**: Multi-column → 2 → 1 column

- **Stats**: Horizontal → stacked

- **Navigation**: Full → hamburger

### Image Behavior

- Product screenshots maintain aspect ratio

- Code blocks use horizontal scroll on narrow screens

- All images on dark backgrounds

## 9. Agent Prompt Guide

### Quick Color Reference

- Brand Accent: "Neon Volt (#faff69)"

- Page Background: "Pure Black (#000000)"

- CTA Green: "Forest Green (#166534)"

- Card Border: "Charcoal (rgba(65,65,65,0.8))"

- Primary Text: "Pure White (#ffffff)"

- Secondary Text: "Silver (#a0a0a0)"

- Active State: "Pale Yellow (#f4f692)"

- Button Surface: "Near Black (#141414)"

### Example Component Prompts

- "Create a hero section on Pure Black (#000000) with a massive headline at 96px Inter weight 900, line-height 1.0. Pure White text. Add a Neon Volt (#faff69) CTA button (dark text, 4px radius, 0px 16px padding) and a ghost button (transparent, 1px solid #4f5100 border)."

- "Design a feature card on black with 1px solid rgba(65,65,65,0.8) border and 8px radius. Title at 24px Inter weight 700, body at 16px in Silver (#a0a0a0). Add a neon-highlighted variant with 1px solid #faff69 border."

- "Build a performance stats bar: large numbers at 72px Inter weight 700 in Pure White. Brief descriptions at 14px in Silver. On black background."

- "Create a Forest Green (#166534) CTA button: white text, 12px 16px padding, 4px radius, 1px solid #141414 border. Hover: bg shifts to #3a3a3a, text to 80% opacity."

- "Design an uppercase section label: 14px Inter weight 600, letter-spacing 1.4px, uppercase. Silver (#a0a0a0) text on black background."

### Iteration Guide

1. Keep everything on pure black — no dark gray alternatives

2. Neon Volt (#faff69) is for accents and CTAs only — never large backgrounds

3. Weight 900 for hero, 700 for headings, 600 for labels, 400-500 for body

4. Active states use Pale Yellow (#f4f692) — not just opacity changes

5. All links hover to Neon Volt — consistent interactive feedback

6. Charcoal borders (rgba(65,65,65,0.8)) are the primary depth mechanism



## Important API and backend rule

There should be a public book API for book catalog data.

Allowed:

- Google Books API
- Open Library API
- Another public books API if cleaner for the implementation

The public book API is only for public book information, such as:

- Book title
- Author
- Cover image
- Description
- Rating if available
- Categories
- Page count
- Published date
- Publisher
- Preview link
- Price if available from the source
- Search results
- Trending or discover-like book data if supported

Do not use a backend for user-specific product data.

Do not use external APIs for user-specific product data.

The following must stay frontend-only for now:

- Saved books
- Reading preferences
- Favorite genres
- Mood selections
- User personalization
- Chat history
- AI recommender state
- Recent searches
- Onboarding completion
- Recommendation settings
- Profile preferences
- Assistant avatar state
- Local mock AI responses
- Local recommendation logic

Everything user-related must be wired from the frontend.

Use local persistence where needed through the template’s existing local storage or cache patterns.

Acceptable frontend-only persistence options:

- Hive through existing cache services
- Existing LocalCacheService
- In-memory state for first implementation
- Local mock repositories
- Local seed data
- Local preference models

Do not add:

- Custom backend
- Supabase
- Firebase Firestore
- Realtime database
- External user profile API
- External personalization API
- External recommendation API
- External chat API
- Remote auth-dependent product storage

The app may call a public book API for public book data only.

The app must not send personal preferences, saved books, chat history, or user-specific recommendation data to external services.

## Existing template understanding

Pave is a domain-empty Flutter app.

The app already includes:

- Typed Dio client
- 5-link interceptor chain
- AppException hierarchy
- TokenManager
- BaseController
- 9 controller mixins
- UserSessionManager
- Hive cache
- Auth screens
- Onboarding shell
- Settings
- 4-tab nav shell

The current nav tabs are placeholders:

- Home
- Discover
- Activity
- Profile

The template has no product-specific home features yet.
`lib/ui/home/features/`* does not exist yet.

Build the Pave book AI product in the template without changing the foundation.

## Architecture rules

Respect the dependency direction:

```text
config → infra → data → ui
```

Do not violate this.

### config

Path:

```text
lib/config/
```

Contains AppConfig, BuildConfig, brand configuration, environment configuration, Firebase options placeholder, and brand-swap surfaces.

Use this only for book API configuration if needed.

If the selected public book API requires no secret key, prefer no secrets.

If a public API key is needed later, use the existing environment pattern.

Do not add user-specific backend secrets.

### infra

Path:

```text
lib/infra/
```

Contains logging, crash reporting, cache, performance tracking, deep links, and infrastructure services.

Do not add product dependencies here.

### data

Path:

```text
lib/data/
```

Contains HTTP, auth engine, repositories, BaseController, controller mixins, shared session handling, response parsing, error mapping, and model-facing data logic.

Product repositories live here.

Book data may use the existing API client.

User-specific data must use local repositories only.

### ui

Path:

```text
lib/ui/
```

Contains features, bindings, controllers, screens, widgets, and optional dimens.

All product screens live here.

### utils and common

Paths:

```text
lib/utils/
lib/common/
```

Contain theme, design system, validators, formatters, loaders, reusable widgets, and cross-cutting utilities.

Add reusable product widgets only when they fit existing conventions.

## Product build rule

Build Pave as a product inside the existing Pave template.

Do not:

- Create a separate architecture
- Add a backend for user data
- Use an external API for user preferences
- Use an external API for chat history
- Use an external API for saved books
- Use an external API for personalization
- Use an external AI chat API in this phase
- Bypass the existing state pattern
- Use raw Dio in UI
- Use raw GetxController
- Hardcode visual values
- Place business logic inside widgets
- Place product DI inside InfraBindings
- Replace the token system
- Build generic chatbot screens
- Use static single-color icon-only visuals as the main visual language

Do:

- Follow the existing architecture
- Create feature triads
- Use BaseController
- Use GetX bindings
- Use DomainBindings for product dependencies
- Use the existing routing system
- Use context.* tokens for visuals
- Keep widgets small
- Create reusable animated UI components
- Use a public books API for public book data only
- Use local mock AI logic for chat and recommendations
- Use local persistence for user-related data
- Structure the app like a production Flutter product

## Feature module convention

Every product feature must live under:

```text
lib/ui/<feature>/
```

Each feature should follow this structure:

```text
lib/ui/<feature>/bin/
lib/ui/<feature>/controllers/
lib/ui/<feature>/screens/
lib/ui/<feature>/widgets/
lib/ui/<feature>/dimens/
```

Use `dimens/` only when the feature needs feature-specific tier-aware sizing.

Each feature must include:

- Controller extending BaseController
- Binding class using Get.lazyPut or the existing DI pattern
- One or more screens
- Small reusable widgets
- Route registration if navigable
- Repository usage when data is needed
- Loading state
- Empty state
- Error state
- Responsive behavior

## Controller rules

Every controller must extend BaseController.

Do not use raw GetxController.

Rules:

- Call `super.onInit()` first
- Use `handleAsyncOperation` for async reads
- Use `handleSaveOperation` for form saves or mutations
- Use `registerDisposer` for cleanup
- Do not override `onClose` unless the feature owns extra resources
- Use available mixins only when useful

Available mixins include:

- Refreshable
- Paginated
- CursorPaginated
- Scrollable
- Savable
- Searchable
- FieldErrors
- KeyboardAware
- ResendTimer

Use tight reactive state.

Avoid broad `Obx` wrappers around full screens.

## Routing rules

Add route constants to:

```text
routes.dart
```

Add route pages to:

```text
app_routes.dart
```

Use the existing `_track(...)` route entry pattern.

Do not create a parallel routing system.

## Dependency injection rules

Register product repositories and product services in:

```text
DomainBindings
```

Do not add product-level dependencies to InfraBindings.

InfraBindings is for permanent infrastructure services only.

DomainBindings is the product extension point.

For this phase, DomainBindings should register:

- Public book catalog repository
- Local AI chat repository
- Local recommendations repository
- Local saved books repository
- Local reading preferences repository
- Local recent searches repository if needed

Example direction:

```dart
Get.lazyPut<BooksRepository>(() => PublicBooksRepository(Get.find()));
Get.lazyPut<AiChatRepository>(() => LocalAiChatRepository());
Get.lazyPut<RecommendationsRepository>(() => LocalRecommendationsRepository());
Get.lazyPut<SavedBooksRepository>(() => LocalSavedBooksRepository(Get.find()));
Get.lazyPut<ReadingPreferencesRepository>(() => LocalReadingPreferencesRepository(Get.find()));
```

Use actual project style and naming from the template.

## State and UI rules

Use GetX the existing way:

- Bindings create dependencies
- Screens locate controllers with Get.find
- Reactive values live in controllers
- UI uses tight Obx rebuild zones
- Each Obx stays close to the reactive value it reads
- Controllers expose clear intent methods

Do not place business logic in widgets.

## Design token rules

Every visual value must come from the existing design token system.

Use:

- `context.colors`
- `context.textStyles`
- `context.appColors`
- `context.appTypography`
- `context.spacing`
- `context.radii`
- `context.shadows`
- `context.borders`
- `context.blurs`
- `context.componentSizes`
- `context.iconSizes`
- `context.motion`
- `context.opacity`
- `context.appTheme.layouts`

Do not hardcode:

- Colors
- Spacing
- Radius
- Shadows
- Typography
- Animation durations
- Opacity
- Icon sizes
- Component sizes
- Layout gutters

Temporary exceptions require a clear TODO token comment.

The app should be re-skinned through BrandProfile and ThemeExtensions, not widget rewrites.

## Visual quality target

Pave should feel like a premium Apple-level AI reading product.

It should feel:

- Alive
- Animated
- Colorful
- Polished
- Intelligent
- Expressive
- Warm
- Premium
- Highly visual
- AI-native

The experience should use:

- Glass morphism
- Animated gradients
- Mesh gradients
- Layered SVG scenes
- Rich vector characters
- Rive avatar states
- Lottie moments
- CustomPainter energy fields
- Smooth transitions
- Premium book cards
- Expressive chat bubbles
- Animated recommendation reveals
- Motion-rich onboarding
- Beautiful empty states
- Friendly error states

## Required package strategy

Use packages carefully. Add only packages that improve the visual outcome, remain readable, and fit the architecture.

### flutter_animate

Use as the main general animation package.

Use for:

- Page entrance animations
- Card stagger animations
- Chat bubble reveal
- Mood chip selection motion
- Book card press effects
- Loading polish
- Assistant motion wrappers
- Feed section reveals
- Search result reveals

Package role:

```yaml
flutter_animate: latest_stable
```

### rive

Use for the living assistant avatar.

Use for:

- Assistant state machine
- Idle expression
- Thinking expression
- Happy expression
- Curious expression
- Excited expression
- Recommending expression
- Error expression
- Loading expression

Package role:

```yaml
rive: latest_stable
```

If no `.riv` asset exists yet, create the Flutter wrapper and fallback animated avatar built with layered widgets, SVG, and CustomPainter.

The wrapper should be easy to swap later when a `.riv` asset is ready.

### lottie

Use for premium animated scenes where Rive is not needed.

Use for:

- Onboarding background moments
- Empty states
- Search empty state
- Saved books empty state
- Recommendation success moment
- Error assistant animation
- Book discovery spark effects

Package role:

```yaml
lottie: latest_stable
```

Use local `.json` Lottie files only.

Do not load remote Lottie files.

### flutter_svg

Use for local custom SVG assets.

Use for:

- Assistant fallback vector layers
- Book glyphs
- Floating genre symbols
- Gradient icon assets
- Decorative AI shapes
- Custom scene pieces
- Layered onboarding visuals

Package role:

```yaml
flutter_svg: latest_stable
```

SVGs must not feel like flat one-color icons.

SVG direction:

- Multi-layered
- Gradient-friendly
- Expressive
- Soft edges
- Depth
- Highlights
- Shadows
- Character-like presence
- Animated through Flutter transforms where possible

### vector_graphics

Use for optimized vector rendering if the app includes many SVG assets.

Use for:

- Compiled vector assets
- Performance-sensitive scenes
- Repeated decorative shapes
- Avatar layers

Package role:

```yaml
vector_graphics: latest_stable
```

Use if the asset pipeline supports it.

### cached_network_image

Use for public book cover images from the book API.

Use for:

- Book covers
- Cover placeholders
- Fade-in images
- Error cover state
- Memory-friendly image caching

Package role:

```yaml
cached_network_image: latest_stable
```

### shimmer

Use for polished loading states.

Use for:

- Book cards
- Chat recommendation cards
- Discover rails
- Search results
- Home feed sections

Package role:

```yaml
shimmer: latest_stable
```

Shimmer colors must come from tokens.

### smooth_page_indicator

Use for onboarding pagination.

Package role:

```yaml
smooth_page_indicator: latest_stable
```

### animations

Use for Material motion where it fits.

Use for:

- Shared axis transitions
- Fade through transitions
- Container transform for book details
- Premium route transitions if consistent with existing routing

Package role:

```yaml
animations: latest_stable
```

### flutter_staggered_grid_view

Use for Discover layouts if needed.

Use for:

- Editorial discovery grid
- Mood collections
- Genre panels
- Book visual clusters

Package role:

```yaml
flutter_staggered_grid_view: latest_stable
```

Use only if it improves Discover.

### flutter_markdown

Use if AI chat replies need styled rich text.

Use for:

- AI reply formatting
- Short paragraphs
- Lists inside assistant replies

Package role:

```yaml
flutter_markdown: latest_stable
```

Keep styling token-driven.

Do not render unsafe remote HTML.

### confetti

Use sparingly.

Use for:

- First saved book
- Reading preference completed
- Rare reward moment

Package role:

```yaml
confetti: latest_stable
```

Do not use constant confetti.

### phosphor_flutter or lucide_icons

Use one premium icon package if the template does not already include a preferred icon set.

Recommended choice:

```yaml
phosphor_flutter: latest_stable
```

Alternative:

```yaml
lucide_icons: latest_stable
```

Use one, not both.

Icons should support the app, not carry the visual identity alone.

### flutter_html

Use only for controlled local content or sanitized public book descriptions if absolutely needed.

Package role:

```yaml
flutter_html: latest_stable
```

Do not use HTML as the main visual system.

Do not load remote interactive HTML scenes.

Prefer Flutter widgets, SVG, Rive, Lottie, and CustomPainter for premium visuals.

Use HTML only if a book API description includes simple HTML and the app needs to render it safely.

## Packages to avoid unless there is a strong reason

Avoid:

- Heavy 3D engines
- Unmaintained animation packages
- Remote animation loading packages
- Random particle packages with poor performance
- WebView-based UI scenes
- Packages that bypass Flutter’s rendering model
- Packages that force hardcoded colors
- Packages that do not fit token-driven styling

## Visual asset strategy

Create an asset system that makes the app feel alive.

Suggested folders:

```text
assets/animations/rive/
assets/animations/lottie/
assets/svg/assistant/
assets/svg/scenes/
assets/svg/icons/
assets/svg/books/
assets/images/book_placeholders/
```

Suggested pubspec asset registration:

```yaml
flutter:
  assets:
    - assets/animations/rive/
    - assets/animations/lottie/
    - assets/svg/assistant/
    - assets/svg/scenes/
    - assets/svg/icons/
    - assets/svg/books/
    - assets/images/book_placeholders/
```

## SVG direction

SVG assets should feel alive and custom.

Do not use basic one-color SVG icons as core visuals.

SVG scenes should have:

- Multiple layers
- Gradients
- Glow shapes
- Highlights
- Soft shadows
- Floating particles
- Book page shapes
- AI wave lines
- Energy rings
- Expressive faces
- Depth

SVGs should be animated through Flutter using:

- AnimatedPositioned
- AnimatedScale
- AnimatedOpacity
- TweenAnimationBuilder
- flutter_animate
- Transform.translate
- Transform.rotate
- CustomPainter overlays

## HTML direction

Do not build the app UI with HTML.

Do not use WebView-based scenes.

Do not rely on remote HTML.

Allowed HTML use:

- Rendering simple sanitized public book descriptions if the selected books API returns HTML
- Local controlled text snippets only when needed

Preferred visual stack:

1. Flutter widgets
2. CustomPainter
3. SVG
4. Rive
5. Lottie
6. HTML only for simple text rendering edge cases

## Assistant avatar direction

Create a Pave assistant avatar that feels alive.

The assistant should have a recognizable visual identity.

Possible identity:

A small AI reading companion made from:

- Gradient orb body
- Expressive eyes
- Floating book pages
- Soft glow ring
- Tiny bookmark-like antenna
- Animated particles
- Layered SVG face
- Rive state machine when asset exists

The assistant should support these states:

- idle
- thinking
- happy
- curious
- excited
- recommending
- error
- loading

The assistant should appear in:

- Onboarding
- Home header
- Chat empty state
- Chat typing state
- Error states
- Recommendation moments
- Search empty state
- Saved books empty state

Create a reusable widget:

```text
PaveAssistantAvatar
```

It should accept:

- state
- size
- mood
- showParticles
- showGlow
- semanticLabel

If Rive exists, it should drive the state machine.

If Rive does not exist, it should use a fallback built from:

- layered SVG
- animated containers
- CustomPainter glow
- flutter_animate loops
- token-driven colors

## AI visual language

Pave should use a distinct AI visual language.

Use:

- Soft gradient waves
- Neural-style lines
- Animated orbs
- Floating book pages
- Glass panels
- Glow rings
- Particle clusters
- Mesh-style gradients
- Animated light trails
- Suggestion chips
- Rich chat cards

Avoid:

- Generic robot icons
- Plain sparkle icons everywhere
- Single-color AI icons
- Overused magic wand visuals
- Basic chat bubbles with no personality

## Glass morphism rules

Use glass morphism with care.

Glass surfaces should include:

- BackdropFilter blur
- Translucent token-driven color
- Token-driven border
- Token-driven radius
- Token-driven shadow
- Readable foreground contrast

Create a reusable widget:

```text
PaveGlassCard
```

It should support:

- child
- padding
- radius
- blur intensity from tokens
- border style from tokens
- optional gradient
- optional glow
- press state if needed

Do not create unreadable glass panels.
Do not hardcode white opacity values.
Add tokens where needed.

## Gradient system

Create reusable gradient widgets.

Suggested widgets:

```text
PaveGradientBackground
PaveAnimatedAIGlow
PaveMeshGradientOrb
PaveParticleField
PaveEnergyRing
```

Gradient styling must come from tokens.

Use gradients for:

- Onboarding scenes
- Home header
- Chat composer
- AI reply bubbles
- Discover hero sections
- Book recommendation cards
- Empty states

Do not make text unreadable over gradients.

## CustomPainter strategy

Use CustomPainter for visuals that should feel alive without relying on image assets.

Suggested painters:

```text
PaveAIGlowPainter
PaveWaveFieldPainter
PaveBookOrbitPainter
PaveParticleConstellationPainter
PaveAssistantAuraPainter
```

Use for:

- Soft AI aura
- Animated background waves
- Floating particle fields
- Assistant glow
- Book orbit scene
- Discovery visual clusters

Painters must read colors from parameters, and callers must pass token-driven colors.

Do not hardcode colors inside painters.

## Main navigation

Replace placeholder tabs with:

- Home
- Discover
- Search
- Profile

Replace the existing Activity placeholder with Search.

Keep the existing nav shell structure where possible.

Do not rebuild the shell unless needed.

## Onboarding

Create three onboarding screens.

Goal:
Introduce Pave as an AI reading companion that helps users find books through taste, mood, goals, and conversation.

### Screen 1

Theme:
Meet your AI reading companion.

Copy direction:
Pave helps you find the right book for your mood, goals, and curiosity.

Visual direction:

- Large animated AI avatar
- Floating book particles
- Colorful AI glow
- Glass panel headline
- Smooth entrance motion
- Premium gradient background
- SVG page orbit around the avatar

### Screen 2

Theme:
Recommendations shaped around you.

Copy direction:
Pave learns from your genres, moods, reading goals, and favorite authors.

Visual direction:

- Animated book cards
- Floating genre chips
- Mood bubbles
- AI signal lines
- Layered glass cards
- Expressive avatar reaction
- Multi-layer SVG scene

### Screen 3

Theme:
Ask for any kind of book.

Copy direction:
Chat with Pave using natural language. Ask for cozy fiction, dark fantasy, short discipline books, books like Atomic Habits, or anything else.

Visual direction:

- Beautiful chat preview
- AI reply bubble with rich book cards
- Animated typing state
- Assistant expression shift
- CTA to start
- Gradient input composer preview

Onboarding technical requirements:

- Use existing onboarding structure where possible
- Use `smooth_page_indicator`
- Persist onboarding completion locally only
- Support all responsive tiers
- Support light and dark mode
- Use local visual assets only

## Home feed

The Home feed is the main Pave surface.

It should feel animated, alive, visual, and personalized.

Home should include:

- Animated assistant header
- Greeting based on local session state or fallback guest state
- AI prompt entry
- Mood chips
- Daily recommendation section
- Personalized book rows
- Animated horizontal book cards
- Glass morphism panels
- AI gradient background
- Saved books preview
- “Because you like...” explanation blocks
- “Ask Pave” chat entry
- Reading mood selector
- Trending prompt suggestions
- Rich empty state if no recommendations exist

Suggested Home sections:

- Your reading wave
- Ask Pave
- Today’s AI picks
- Based on your mood
- Trending in fantasy
- Short books for focus
- Because you liked self-growth
- New releases worth asking about

Home interaction requirements:

- Mood chips animate on select
- Book cards use polished entrance animation
- Assistant avatar reacts when mood changes
- CTA cards use glass morphism and gradients
- Loading state uses shimmer or custom animated placeholders
- Empty state feels designed, not generic

## AI Chat

Create a premium AI chat experience.

The chat is a core feature, not a basic text box.

Chat should include:

- User message bubbles
- AI message bubbles
- Animated typing indicator
- Rich book recommendation cards inside AI replies
- Assistant avatar states
- Suggested prompts
- Chat empty state
- Loading state
- Error state
- Retry affordance
- Smooth message entrance animation
- Gradient input composer
- Glass input surface
- Keyboard-aware layout

AI message design:

AI replies should feel beautiful and layered.

An AI reply may include:

- Natural language answer
- 2 to 5 recommended books
- Book title
- Author
- Cover image
- Rating
- Price if available
- Category
- Short reason for recommendation
- CTA buttons:
  - Save
  - Preview
  - Details
  - Similar

Chat sample prompts:

- Find me a dark fantasy book.
- Give me a short book about discipline.
- Recommend something like Atomic Habits.
- I want a cozy fiction book.
- Find me a book under $15.
- What should I read after Dune?
- Give me a beginner book about psychology.
- I want a book that feels calm.

Chat controller requirements:

- Extend BaseController
- Manage messages as RxList
- Manage assistant state
- Manage input text
- Manage typing state
- Use local AI repository
- Register text controller disposal
- Expose methods:
  - sendMessage
  - retryLastMessage
  - selectSuggestedPrompt
  - saveBook
  - openBookDetails
  - clearConversation if needed

AI behavior for now:

- Do not call an external AI API
- Use local mock AI response logic
- Infer intent from local keyword matching
- Optionally use public book API search results as source book candidates
- Generate response text locally
- Generate recommendation reasons locally
- Keep all chat history local

## Discover

Discover should show broader book trends and exploration paths.

Discover should include:

- Trending books
- Top-rated books
- Popular genres
- New releases
- Editor-style AI picks
- Mood collections
- Books people are asking Pave about
- Animated category tiles
- Genre rails
- Rich gradient sections
- Visual cards that feel editorial and AI-native

Suggested sections:

- Trending now
- New releases
- Top rated this week
- AI-curated collections
- Books people ask Pave about
- Explore by mood
- Explore by genre
- Quick paths into chat

Discover should feel like a colorful AI discovery magazine, not a plain grid.

Book data source:

- Use public book API where useful
- Fall back to local mock book data if API fails
- Do not use backend-powered trending
- Do not use user-specific remote personalization

## Search

Search should support both normal book search and intent-based AI search.

Search should include:

- Search text field
- Genre chips
- Mood chips
- Recent searches
- Suggested AI prompts
- Animated empty state
- Search results
- Book result cards
- Loading shimmer
- Error state
- No-results state
- Quick jump into chat

Search modes:

- Normal book search through public book API
- AI intent search through local recommender logic

Example intent searches:

- Find me a dark fantasy book.
- Give me a short book about discipline.
- Recommend something like Atomic Habits.
- I want a cozy fiction book.
- Find books similar to The Alchemist.
- I want a fast book about money.
- Show me books for creative thinking.

Search controller requirements:

- Extend BaseController
- Use Searchable mixin if it matches existing template patterns
- Debounce search input if a utility already exists or create clean reusable logic
- Use repository layer
- Keep search state typed
- Expose recent searches locally
- Expose selected genre and mood filters
- Support clear search

## Profile

Profile should include:

- Reading preferences
- Saved books
- Favorite genres
- Favorite moods
- Recommendation settings
- Account settings
- App settings
- Sign out
- Profile avatar or assistant-linked user identity surface

Profile data rules:

- Everything user-specific is local
- Saved books are local
- Preferences are local
- Recent moods are local
- Recommendation settings are local

Profile should use:

- Glass cards
- Gradient sections
- Animated preference chips
- Saved book carousel
- Elegant settings rows
- Visual reading taste summary

Use existing settings and auth conventions where appropriate.

## Book Details

Create a Book Details screen if a recommendation card opens details.

Book Details should include:

- Cover image
- Title
- Author
- Rating
- Price if available
- Description
- Categories
- Page count if available
- Published date if available
- Publisher if available
- AI reason why recommended
- Similar books
- Save button
- Preview or external link button if available

Book details should use animated hero transitions where appropriate.

Public book API data is allowed here.

User saved state stays local.

## Saved Books

Saved books may live inside Profile first.

Saved book functionality should include:

- Save book
- Unsave book
- Saved state indicator
- Saved books list
- Empty state

Saved books must be local-only.

Use existing cache or local storage patterns.

Do not create a backend for saved books.

## Data layer

Create a clean repository layer for book discovery.

Suggested folders:

```text
lib/data/repositories/books/
lib/data/repositories/recommendations/
lib/data/repositories/chat/
lib/data/repositories/saved_books/
lib/data/repositories/preferences/
```

Suggested repositories:

```text
BooksRepository
PublicBooksRepository
RecommendationsRepository
LocalRecommendationsRepository
AiChatRepository
LocalAiChatRepository
SavedBooksRepository
LocalSavedBooksRepository
ReadingPreferencesRepository
LocalReadingPreferencesRepository
```

Suggested model folders:

```text
lib/data/models/books/
lib/data/models/recommendations/
lib/data/models/chat/
lib/data/models/preferences/
```

Suggested models:

```text
BookModel
BookAuthorModel
BookImageModel
BookPriceModel
BookRecommendationModel
BookSearchResultModel
ChatMessageModel
ChatMessageRole
AiAssistantState
AiRecommendationResponseModel
UserReadingPreferenceModel
GenreModel
MoodModel
SavedBookModel
RecentSearchModel
```

BookModel should support:

- id
- title
- subtitle
- authors
- description
- thumbnailUrl
- coverUrl
- categories
- averageRating
- ratingsCount
- pageCount
- publishedDate
- publisher
- previewLink
- infoLink
- price
- currencyCode
- source

The repository should map public API responses into app-owned models.

Do not bind UI directly to the public API response shape.

## Public book API rules

Use the existing HTTP system:

- ApiClient
- HttpService
- Dio chain
- HttpResponseParser
- StandardResponse.data unwrapping if the template requires it
- StatusCodeMapper
- AppException

Public endpoints should pass:

```dart
Options(extra: {'skipAuth': true})
```

Repositories receive response data and map manually to models.

The data layer should never throw raw DioException.

Everything should become a typed AppException.

Controllers should expose user-safe error messages from AppException.userMessage.

If a public book API response does not match the template’s StandardResponse format, create a clean parser or adapter inside the repository layer. Do not leak this complexity into UI.

## Local AI recommender rules

Until a real AI backend is explicitly requested, create local AI responses.

The local AI recommender should:

- Accept a user message
- Infer basic intent from keywords
- Use local preferences where available
- Optionally use public book API search results as book candidates
- Return a friendly AI reply
- Include 2 to 5 book recommendations
- Include reasons for each recommendation
- Include categories and mood metadata
- Simulate typing delay through controller state, not blocking UI
- Keep chat history local

Do not use a real AI API in this phase.

## Error handling

Every feature should support:

- Loading
- Content
- Empty
- Error
- Retry

Use existing AppException mapping.

Do not show raw technical errors to users.

Error UI should match Pave visual direction:

- Friendly assistant expression
- Glass error card
- Retry CTA
- Short useful message

## Main navigation implementation

Replace placeholder tabs with:

- Home
- Discover
- Search
- Profile

Replace the existing Activity placeholder with Search.

Keep the existing nav shell structure where possible.

Do not rebuild the shell unless needed.

## Suggested file structure

Product UI:

```text
lib/ui/home/
  bin/
  controllers/
  screens/
  widgets/
  dimens/

lib/ui/chat/
  bin/
  controllers/
  screens/
  widgets/
  dimens/

lib/ui/discover/
  bin/
  controllers/
  screens/
  widgets/
  dimens/

lib/ui/search/
  bin/
  controllers/
  screens/
  widgets/
  dimens/

lib/ui/profile/
  bin/
  controllers/
  screens/
  widgets/
  dimens/

lib/ui/books/
  bin/
  controllers/
  screens/
  widgets/
  dimens/
```

Shared product widgets:

```text
lib/ui/shared/widgets/
  pave_assistant_avatar.dart
  pave_glass_card.dart
  pave_gradient_background.dart
  pave_book_card.dart
  pave_mood_chip.dart
  pave_ai_prompt_chip.dart
  pave_typing_indicator.dart
  pave_empty_state.dart
  pave_error_state.dart
  pave_animated_orb.dart
  pave_particle_field.dart
  pave_energy_ring.dart
```

Data:

```text
lib/data/models/books/
lib/data/models/chat/
lib/data/models/recommendations/
lib/data/models/preferences/

lib/data/repositories/books/
lib/data/repositories/chat/
lib/data/repositories/recommendations/
lib/data/repositories/saved_books/
lib/data/repositories/preferences/
```

Assets:

```text
assets/animations/rive/
assets/animations/lottie/
assets/svg/assistant/
assets/svg/scenes/
assets/svg/icons/
assets/svg/books/
assets/images/book_placeholders/
```

## Onboarding implementation

Create three onboarding screens.

Use:

- flutter_animate
- smooth_page_indicator
- PaveAssistantAvatar
- PaveGradientBackground
- PaveGlassCard
- Layered SVG scenes
- Local Lottie if available
- Local Rive if available

Persist onboarding completion locally.

Do not connect onboarding to a backend.

## Home implementation

Home should include:

- Animated assistant header
- Mood chips
- AI prompt entry
- Daily recommendations
- Personalized local recommendation rows
- Public API book rails where useful
- Saved books preview from local storage
- “Because you like...” explanation blocks based on local preferences
- Glass morphism sections
- Animated gradients
- Rich loading and empty states

## Chat implementation

Chat should include:

- Local chat state
- Local AI response generator
- Public book lookup as optional candidate source
- Local chat history
- Local saved book actions
- Assistant avatar states
- Rich recommendation cards
- Beautiful animated bubbles
- Glass input composer
- Keyboard-aware layout

Do not connect to a real AI API.

## Discover implementation

Discover should include:

- Public API-powered book sections where useful
- Local curated fallback sections
- Editorial AI-style collections
- Genre rails
- Mood collections
- Trending-like sections generated from public API queries or local curated lists

Do not use backend analytics for trends.

## Search implementation

Search should include:

- Public API book search
- Local AI intent search
- Recent searches stored locally
- Filters stored locally
- Results mapped into BookModel
- Loading, empty, error states

## Profile implementation

Profile should include:

- Local reading preferences
- Local saved books
- Local favorite genres
- Local favorite moods
- Local recommendation settings
- Existing account/settings routes where appropriate
- Sign out through existing auth/session patterns

Do not add remote profile storage.

## Responsive requirements

Every screen must work across:

- small
- medium
- large
- miniTablet
- tablet
- tabletLarge

Requirements:

- No overflow
- Readable typography
- Proper gutters
- Adaptive card layouts
- Chat remains usable with keyboard
- Onboarding hero scales
- Book rows work on tablets
- Profile sections adapt
- Discover grids adapt

Use existing tier-aware tokens.

## Dark mode

Support dark mode from the start.

Dark mode should feel premium, not like a simple color inversion.

Use:

- Deep AI gradients
- Glass surfaces
- Readable text contrast
- Subtle glow
- Token-driven colors

## Accessibility

Keep the app visually rich but usable.

Requirements:

- Readable contrast
- Tappable targets
- Meaningful semantics where useful
- Text scaling awareness
- No critical info shown only through animation
- Reduced motion awareness if the template supports it

## Copywriting tone

Pave should speak like a warm AI reading companion.

Tone:

- Smart
- Friendly
- Concise
- Calm
- Useful
- Curious

Avoid:

- Robotic replies
- Long paragraphs
- Fake hype
- Generic chatbot wording

Example AI reply:

```text
I’d start with these. They match the focused, practical tone you asked for, without feeling too dense.
```

## Local AI response examples

For:

```text
Recommend something like Atomic Habits
```

Return:

- Tiny Habits
- Deep Work
- The Power of Habit
- Essentialism

For:

```text
I want a cozy fiction book
```

Return:

- Legends & Lattes
- The House in the Cerulean Sea
- A Psalm for the Wild-Built

For:

```text
Find me a dark fantasy book
```

Return:

- The Black Company
- The Poppy War
- The Blade Itself
- Ninth House

For:

```text
Give me a short book about discipline
```

Return:

- Discipline Is Destiny
- Make Your Bed
- The War of Art

## Implementation phases

### Phase 1

Create the Pave product domain structure.

Tasks:

- Add routes
- Replace placeholder tabs
- Create feature folders
- Add bindings
- Add placeholder product screens
- Register product dependencies in DomainBindings
- Add shared product widgets folder
- Add asset folders
- Add selected packages

### Phase 2

Create data models and repositories.

Tasks:

- BookModel
- ChatMessageModel
- BookRecommendationModel
- UserReadingPreferenceModel
- SavedBookModel
- RecentSearchModel
- PublicBooksRepository
- LocalAiChatRepository
- LocalRecommendationsRepository
- LocalSavedBooksRepository
- LocalReadingPreferencesRepository

### Phase 3

Build onboarding.

Tasks:

- Three animated screens
- Assistant avatar hero
- Page indicator
- Responsive layout
- Start CTA
- Local onboarding persistence
- Design-token-only styling

### Phase 4

Build Home feed.

Tasks:

- Animated assistant header
- Mood chips
- Recommendation sections
- Glass cards
- Book carousels
- AI prompt entry
- Loading, empty, error states

### Phase 5

Build AI Chat.

Tasks:

- Chat controller
- Message list
- Input composer
- Typing state
- Assistant states
- Rich recommendation cards
- Suggested prompts
- Retry behavior
- Local chat persistence if needed

### Phase 6

Build Discover.

Tasks:

- Trending-like books
- Top rated books
- Genres
- AI collections
- Animated tiles
- Gradient sections
- Public API where useful
- Local fallback data

### Phase 7

Build Search.

Tasks:

- Search input
- Intent prompts
- Filters
- Public API results
- Recent searches
- Empty states
- AI handoff

### Phase 8

Build Profile.

Tasks:

- Local preferences
- Local saved books
- Recommendation settings
- Account settings
- Sign out

### Phase 9

Build Book Details.

Tasks:

- Detail screen
- Hero cover
- Metadata
- AI reason
- Similar books
- Save action
- Preview link

### Phase 10

Polish.

Tasks:

- Responsive testing across all tiers
- Dark mode pass
- Animation timing pass
- Token cleanup
- Error copy
- Empty states
- Loading states
- Code cleanup
- Remove duplicate widgets

## Quality bar

The result should look and feel like a real premium AI book product.

Every screen should have:

- Strong visual identity
- Useful state management
- Polished loading state
- Designed empty state
- Friendly error state
- Smooth motion
- Responsive layout
- Token-driven styling
- Small reusable widgets
- Clean controller logic
- No architecture shortcuts

## Before coding each feature

Before writing code:

1. Identify existing Pave template conventions for the area being touched.
2. Create files in the correct layer.
3. Add or reuse models.
4. Add or reuse repositories.
5. Register DI in DomainBindings.
6. Create a controller extending BaseController.
7. Add the binding.
8. Add the route if needed.
9. Build the screen with token-only styling.
10. Keep Obx rebuilds tight.
11. Add loading, empty, error, and retry states.
12. Add responsive behavior.
13. Keep TODOs clean and specific.

## Output expectations

Generate production-style Flutter code that fits the Pave template.

Do not explain generic Flutter basics.
Do not rebuild the architecture.
Do not simplify the design into basic screens.
Do not skip token usage.
Do not create placeholder-only UI unless the phase explicitly asks for placeholder screens.
Do not connect user-specific data to a backend.
Do not connect user-specific data to an external API.
Do not connect to a real AI API in this phase.

Use a public book API only for public book catalog/search data.

Keep everything user-related local and frontend-wired.

Build Pave as a polished, animated, AI-native book recommender inside the existing Pave template.