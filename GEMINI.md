# Navaxi Demo Launch Context

## Mission
Ship the Navaxi demo first. Focus only on the required user journeys and deployment readiness.

## Working Style
- Small surgical edits only.
- Prefer one exact file per patch.
- Before editing, summarize exactly what will change.
- After editing, show the diff.
- Confirm which files changed.
- Do not refactor broadly.
- Do not invent new architecture unless explicitly requested.

## Hard Rules
- Do not change Supabase/auth logic unless explicitly requested.
- Do not change routes unless explicitly requested.
- Do not change backend/database/demo vault/admin logic unless explicitly requested.
- Do not edit navbar components until the final navbar pass.
- Preserve working behavior.
- UI polish should be mobile-first.

## Current Priority Pages
1. app/demo-accounts/page.tsx
2. app/build-project/page.tsx
3. app/list-property/page.tsx
4. app/page.tsx
5. app/demo-view/page.tsx

## Known Routes
- / = platform/home
- /demo-view = properties browse page
- /demo-accounts = account/workspace
- /build-project = build project
- /list-property = list/sell intake
- /contact = contact
- /support = support

## Completed Checkpoints
- Sign-in page is clean and works.
- Workspace account area and journey cards are mostly polished.
- Build Project page looks good.
- List / Sell page no longer jumps/slides.
- Listing progress strip and container are mostly aligned.
- City step consultation button is polished.
- iPhone SE layout is close and usable.

## Current Active Task
Continue polishing app/list-property/page.tsx one listing stage at a time.

## Listing Page Design Rules
- The listing journey must be stable, not carousel-like.
- No horizontal sliding.
- Container should stay visually locked between the upper journey area and bottom business/navigation icons.
- Prefer internal container scroll over outer page scroll.
- Keep language simple and non-technical.
- Avoid duplicated progress/stage information.
- Current future UI direction: merge the external progress strip into the internal stage header row, creating a Stage Progress Header.

## Modular Dimension System — Future Direction

Navaxi listing dimensions must be designed as modular, conditional data units, not fixed global fields.

Current demo UI may hardcode dimensions in app/list-property/page.tsx, but future architecture should allow admin-configured dimensions with visibility rules.

A dimension, feature, highlight, or local requirement should eventually support:
- city-specific visibility
- property-type visibility
- purpose-specific visibility
- category-specific visibility
- dependency on previous selected answers
- exclusion when equivalent data already exists earlier
- custom icon support
- display order
- future custom legal/compliance/local-market fields
- local market classification fields
- future business-owner configurable compliance notices

Example:
In Jamshedpur, local market classification can strongly affect conversion and verification. Areas managed by Tata Steel / JUSCO can imply different electricity reliability, water reliability, maintenance, road quality, area trust, legal formalities, and buyer confidence compared with government-managed or tribal/local land areas nearby.

Some Tata Steel / TISCO land may involve lease/sublease structures and different local formalities. Nearby areas may use different land measurement language and different local expectations. A single local tag can carry many layers of market meaning.

Do not treat all dimensions as globally applicable.
Avoid duplicate or repeated prompts.
Avoid user-controlled marketing language where structured Navaxi tags should exist.
Design UI sections as friendly guided inputs, but think of the data as structured business intelligence.
Future admin tools should allow dimensions to appear or hide based on city, category, purpose, property type, and previous answers.

Important:
Do not build this full modular engine now.
This note is future direction only.
