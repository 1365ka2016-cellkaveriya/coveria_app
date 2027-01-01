# مبلاژ — Visual redesign brief

## Approved direction
A premium, cheerful, modern visual identity. Real furniture and upholstery photography, bespoke illustrated icons, vivid but disciplined color, polished spacing, clear hierarchy, and consistent components across every screen.

## Non-negotiable product constraints
- Preserve every existing feature and user flow while redesigning presentation.
- Preserve locally saved orders, measurements, fabric requests, and cooperation requests; do not rename or discard existing SharedPreferences keys.
- Keep Persian RTL behavior and the app name «مبلاژ».
- The project and all resulting intellectual property, source code, assets, brand, and infrastructure remain 100% owned and controlled by the user. Do not grant third-party ownership.
- Do not present mock data, sample fabrics, or local-only submissions as live services.

## Visual system
- Canvas: warm near-white with subtle color-tinted section backgrounds; avoid heavy dark surfaces.
- Primary: vivid coral-pink (#FF3D81); supporting colors: sunny yellow (#FFC400), mint/teal (#00BFAF), sky blue, lilac, and clean white.
- Use color intentionally: strong hero accent, restrained gradients, soft elevation, rounded but not toy-like surfaces.
- Typography: Persian-friendly, strong page titles, short supporting copy, consistent weights and spacing.
- Icons: one coherent custom icon family with rounded geometry and meaningful category illustrations; avoid default-looking generic icon lists.
- Photography: real, high-resolution sofas, upholstery details, fabric textures, before/after cover transformations. Use licensed, owned, or explicitly approved assets; do not embed unverified remote image URLs as permanent production assets.

## Screen direction
1. Home: editorial hero with real sofa photography, brand promise, prominent actions, and visual category tiles.
2. Learning: image-led lesson cards with clear progress/lesson states.
3. Orders: visual sofa/cover selection, readable pricing form, clear calculation summary.
4. Measurement: illustrated numbered measurement guide and accessible entry fields; retain saved measurement behavior.
5. Account: polished profile, order history, and settings cards.
6. Fabric showcase: real fabric swatches/photos, color and texture selection, clear sample-data disclosure.
7. Cooperation: inviting recruitment/partner hero and refined application form.

## Implementation and quality gates
- First inspect the complete current app and dependencies; refactor incrementally rather than replacing business logic wholesale.
- Add reusable design tokens, typography, buttons, cards, navigation, and image components.
- Add image assets only when their source/license and packaging are clear.
- Keep all current screens and routes reachable.
- Run flutter pub get, flutter analyze lib, and an Android APK build.
- Inspect screenshots on a phone-sized viewport and verify RTL, overflow, contrast, and touch targets.
- Do not label a build final or ask the user to install it until the artifact exists and the redesigned screens have been inspected.
