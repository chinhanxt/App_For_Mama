## Why

The core accounting change defines what the app must do, but the product still needs a clear mobile UI/UX direction so it feels approachable, fast to learn, and pleasant to use every day. Defining the design language now will prevent the first implementation from drifting into a cramped, enterprise-style interface that conflicts with the app's single-owner workflow.

## What Changes

- Define a friendly, rounded mobile design system with large corner radii, soft surfaces, warm colors, and clear typography.
- Define screen-level UX requirements for the owner access, home, daily entry, reporting, and menu management flows.
- Define feedback, microcopy, and motion requirements so interactions feel reassuring, lightweight, and easy to understand.
- Establish UI rules that prioritize whitespace, low cognitive load, and fast repeated use on mobile.

## Capabilities

### New Capabilities
- `friendly-design-system`: Visual language, color, typography, spacing, shape, iconography, and card/button styling for the mobile app.
- `mobile-screen-flows`: Mobile-first information architecture and screen behavior for the primary owner flows.
- `feedback-and-motion`: Interaction feedback, empty states, microcopy, and motion behavior that support a calm and friendly experience.

### Modified Capabilities

None.

## Impact

- Affects Flutter app theming, shared components, navigation structure, and screen layout decisions.
- Establishes reusable design tokens and component expectations that later feature work should follow.
- Shapes the presentation of capabilities already defined in `add-accounting-core`, especially access, daily totals, reports, and menu management.
