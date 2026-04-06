## Context

The repository now has an OpenSpec change for the accounting core, but there is not yet a dedicated UI/UX plan for how those flows should look and feel on mobile. The target user is a single shop owner who needs the app to feel instantly understandable, low-stress, and pleasant during repeated daily use.

The requested design direction is explicitly friendly, rounded, soft, and approachable, with a visual reference closer to a modern consumer mobile product than a back-office management tool. At the same time, the app is still a working utility, so the design must support repeated quantity entry without becoming decorative or inefficient.

## Goals / Non-Goals

**Goals:**
- Define a coherent mobile design language that feels friendly, rounded, modern, and safe to use.
- Keep the UI simple, airy, and readable for first-time use with minimal explanation.
- Support fast repeated actions for daily quantity entry without sacrificing warmth or clarity.
- Provide reusable component and feedback rules that can scale with future features.
- Align the emotional tone of the product with the single-owner accounting workflow.

**Non-Goals:**
- Desktop-specific layout design or tablet-optimized split-screen patterns.
- High-density analytics dashboards or enterprise administration patterns.
- A mascot-heavy or gamified experience that overwhelms the accounting purpose.
- Final visual asset production such as custom illustration files, icon packages, or brand artwork.

## Decisions

### 1. Use a consumer-friendly visual language instead of an enterprise utility style

The app will use large corner radii, soft surfaces, bright-but-gentle color choices, warm neutrals, and modern rounded typography.

Rationale:
- The owner should feel welcomed rather than confronted by a rigid bookkeeping tool.
- Rounded shapes and soft spacing reduce visual harshness and make repeated use less tiring.
- The visual language matches the requested Airbnb plus Duolingo-inspired direction without copying either product directly.

Alternatives considered:
- Neutral enterprise layout with simple Material defaults: rejected because it would feel too generic and stiff.
- Highly playful cartoon style: rejected because it risks undermining trust and operational clarity.

### 2. Design mobile screens around one primary action at a time

Each primary screen will emphasize a single main task, with secondary actions visually separated and less dominant.

Rationale:
- This lowers cognitive load for a first-time or distracted user.
- It supports the owner's repetitive daily workflow better than multi-panel dashboards.

Alternatives considered:
- Information-dense dashboard home: rejected because it front-loads too much data.

### 3. Use variable density by screen type

The app will use airy spacing for access and navigation screens, medium density for reports and menu management, and compact-friendly density for daily quantity entry.

Rationale:
- Not every screen should have the same visual density.
- Daily quantity entry must remain efficient even within a soft design language.

Alternatives considered:
- Uniform card size and spacing across every screen: rejected because it would either waste space or feel too dense everywhere.

### 4. Build around reusable rounded components

The design will rely on a reusable component set including primary buttons, icon buttons, search fields, cards, quantity controls, chips, bottom sheets, and empty states.

Rationale:
- A component-driven system keeps future screens visually consistent.
- Rounded UI can drift quickly without shared rules for radius, spacing, and shadow behavior.

Alternatives considered:
- Screen-by-screen custom styling: rejected because it increases inconsistency risk.

### 5. Use friendly microcopy and calm feedback

The app will favor short, human, reassuring text and clear interaction feedback for save, sync, empty, and error states.

Rationale:
- The emotional tone of the product depends as much on language and feedback as on shape and color.
- Friendly microcopy can reduce the stress of bookkeeping tasks.

Alternatives considered:
- Neutral system-style labels only: rejected because they feel colder and less supportive.

### 6. Use light motion with restrained bounce

The design will allow subtle spring or bounce effects for key interactions such as quantity changes, state confirmations, and screen transitions, but will avoid exaggerated or constant motion.

Rationale:
- Motion can make the app feel alive and responsive.
- Too much motion would slow repeated use and make the product feel gimmicky.

Alternatives considered:
- No motion beyond default platform changes: rejected because it misses part of the desired warmth.
- Heavy playful animation: rejected because it conflicts with utility and speed.

## Risks / Trade-offs

- [Risk] A highly rounded UI may reduce information density on smaller screens. → Mitigation: use compact-friendly cards and tighter vertical rhythm on daily entry screens.
- [Risk] Friendly visuals could become overly playful and weaken trust in the data. → Mitigation: keep typography strong, numbers highly legible, and decorative elements restrained.
- [Risk] Pastel colors may hurt contrast or readability. → Mitigation: keep text contrast high and use soft backgrounds with stronger foreground text.
- [Risk] Motion could slow repeated actions if overused. → Mitigation: reserve motion for key state changes and keep durations short.
- [Risk] Illustration-heavy screens may distract from workflows. → Mitigation: use illustration mainly for access screens, welcome states, and empty states rather than operational lists.

## Migration Plan

This change can be implemented in parallel with the accounting core implementation, but the visual system should be established early so feature screens do not need major restyling later.

1. Define design tokens for color, typography, radius, spacing, elevation, and motion.
2. Build reusable rounded components and interaction states.
3. Apply the design system to the access, home, daily entry, report, and menu screens.
4. Validate readability, touch comfort, and repeated-entry efficiency on mobile-sized layouts.
5. Refine copy, animation, and empty-state presentation after the main flows are in place.

Rollback approach:
- The visual layer can fall back to simpler shared components if the full design system proves too heavy.
- Motion and illustration can be reduced independently without changing the underlying feature behavior.

## Open Questions

- Should the home screen be a lightweight welcome hub or open directly into today's entry flow after unlock?
- Does the owner prefer plus/minus controls, direct numeric input, or a hybrid control for quantity entry?
- How expressive should the copy be in Vietnamese before it starts to feel too playful for a business tool?
- Should the initial release include a dark mode variant or focus only on a polished light theme first?
