---
name: Vital
colors:
  surface: '#fbf9f9'
  surface-dim: '#dbdad9'
  surface-bright: '#fbf9f9'
  surface-container-lowest: '#ffffff'
  surface-container-low: '#f5f3f3'
  surface-container: '#efeded'
  surface-container-high: '#e9e8e7'
  surface-container-highest: '#e3e2e2'
  on-surface: '#1b1c1c'
  on-surface-variant: '#5b403d'
  inverse-surface: '#303031'
  inverse-on-surface: '#f2f0f0'
  outline: '#906f6c'
  outline-variant: '#e4beb9'
  surface-tint: '#bb171c'
  primary: '#b7131a'
  on-primary: '#ffffff'
  primary-container: '#db322f'
  on-primary-container: '#fffbff'
  inverse-primary: '#ffb4ac'
  secondary: '#5d5f5f'
  on-secondary: '#ffffff'
  secondary-container: '#dfe0e0'
  on-secondary-container: '#616363'
  tertiary: '#006578'
  on-tertiary: '#ffffff'
  tertiary-container: '#008097'
  on-tertiary-container: '#f9fdff'
  error: '#ba1a1a'
  on-error: '#ffffff'
  error-container: '#ffdad6'
  on-error-container: '#93000a'
  primary-fixed: '#ffdad6'
  primary-fixed-dim: '#ffb4ac'
  on-primary-fixed: '#410002'
  on-primary-fixed-variant: '#93000d'
  secondary-fixed: '#e2e2e2'
  secondary-fixed-dim: '#c6c6c7'
  on-secondary-fixed: '#1a1c1c'
  on-secondary-fixed-variant: '#454747'
  tertiary-fixed: '#afecff'
  tertiary-fixed-dim: '#72d4ef'
  on-tertiary-fixed: '#001f27'
  on-tertiary-fixed-variant: '#004e5d'
  background: '#fbf9f9'
  on-background: '#1b1c1c'
  surface-variant: '#e3e2e2'
typography:
  headline-xl:
    fontFamily: Plus Jakarta Sans
    fontSize: 32px
    fontWeight: '700'
    lineHeight: 40px
  headline-md:
    fontFamily: Plus Jakarta Sans
    fontSize: 24px
    fontWeight: '600'
    lineHeight: 32px
  headline-sm:
    fontFamily: Plus Jakarta Sans
    fontSize: 20px
    fontWeight: '600'
    lineHeight: 28px
  body-lg:
    fontFamily: Lexend
    fontSize: 18px
    fontWeight: '400'
    lineHeight: 28px
  body-md:
    fontFamily: Lexend
    fontSize: 16px
    fontWeight: '400'
    lineHeight: 24px
  body-sm:
    fontFamily: Lexend
    fontSize: 14px
    fontWeight: '400'
    lineHeight: 20px
  label-md:
    fontFamily: Lexend
    fontSize: 14px
    fontWeight: '500'
    lineHeight: 16px
    letterSpacing: 0.02em
  label-sm:
    fontFamily: Lexend
    fontSize: 12px
    fontWeight: '500'
    lineHeight: 16px
rounded:
  sm: 0.25rem
  DEFAULT: 0.5rem
  md: 0.75rem
  lg: 1rem
  xl: 1.5rem
  full: 9999px
spacing:
  unit: 4px
  container-padding: 20px
  gutter: 16px
  stack-sm: 8px
  stack-md: 16px
  stack-lg: 24px
  section-gap: 40px
---

## Brand & Style

The brand personality focuses on empathy, urgency, and clinical reliability. The design system adopts a **Modern Corporate** aesthetic with a lean toward **Minimalism**, ensuring the interface feels life-saving yet approachable. By utilizing high levels of whitespace and a restrained color palette, the UI reduces cognitive load for donors who may be in stressful or time-sensitive situations. 

The emotional response should be one of "calm efficiency." The use of soft shadows and generous rounding bridges the gap between a sterile medical tool and a friendly community platform. This system prioritizes clarity and legibility to support a diverse demographic of users across both English and Bangla scripts.

## Colors

The palette is anchored by a vibrant **Vital Red**, used intentionally for primary actions and critical blood-type information. **White** serves as the primary surface color to maintain a clinical, "lab-clean" feel. **Availability Green** is reserved strictly for positive status indicators, such as donor eligibility or blood stock availability. 

Neutral tones are pulled from a cool-gray spectrum to prevent the interface from feeling too warm, which helps maintain a professional medical context. The background is slightly off-white to reduce eye strain and provide contrast for the white cards.

## Typography

This design system utilizes a dual-font strategy to balance character and readability. **Plus Jakarta Sans** is used for headlines; its soft, geometric curves feel modern and welcoming. For body text and data-heavy labels, **Lexend** is employed specifically for its high legibility and "hyper-readable" characteristics, which are essential for medical instructions.

Both fonts are selected for their excellent support of Latin characters and their harmonious pairing with standard Bangla typefaces (like Hind Siliguri or Noto Sans Bengali). When rendering Bangla, the line-height should be increased by 15-20% to accommodate the script's ascending and descending loops.

## Layout & Spacing

The layout follows a **Fixed-Width Fluid** model optimized for mobile-first usage. A standard 4-column grid is used for mobile, while a 12-column grid is used for tablet and desktop views, with content constrained to a maximum readable width of 1200px.

Spacing is based on a **4px baseline grid**. Elements are grouped using proximity to indicate relationship, with "stack" variables defining the vertical rhythm between related items (e.g., a headline and its supporting body text). Card components always utilize the `container-padding` for internal content to maintain a consistent visual breathability.

## Elevation & Depth

Depth is achieved through **Ambient Shadows** rather than harsh borders. This system uses low-opacity, highly diffused shadows (Color: `#E53935` at 4% opacity for active elements, or `Neutral` at 8% for standard cards) to create a soft, tactile feel. 

The elevation hierarchy is minimal:
- **Level 0 (Flat):** Background and secondary surfaces.
- **Level 1 (Soft):** Default state for cards and interactive containers.
- **Level 2 (Lifted):** Hover states, active buttons, and bottom sheets.
- **Level 3 (Modal):** Critical alerts and navigation menus, accompanied by a subtle background dimming.

## Shapes

The design language is defined by "Soft Logic." A consistent **16px radius** is applied to all primary cards to create a friendly, non-threatening appearance. Buttons and input fields use a slightly tighter **12px radius** to maintain a distinct "interactive" feel while remaining cohesive with the overall rounded aesthetic. Small components like tags or status indicators should use pill-shaping (fully rounded) to differentiate them from structural containers.

## Components

- **Buttons:** Primary buttons are solid `Primary Red` with white text. Secondary buttons use a `Primary Red` outline with a transparent background. 
- **Cards:** Cards are the primary organizational unit. They feature a white background, the defined 16px radius, and a Level 1 soft shadow. 
- **Input Fields:** Fields utilize a light gray stroke that thickens and changes to `Primary Red` on focus. Labels sit outside the field in `label-md` style.
- **Status Chips:** Small, pill-shaped indicators. For "Available to Donate," use the `Accent Green` with 10% opacity for the background and 100% opacity for the text.
- **Donation Tracker:** A specialized progress component using a thick 8px stroke to show the timeline of the donation process.
- **Blood Type Badges:** Distinctive circular or rounded-square components with high-contrast `headline-sm` text for immediate identification.
- **Bottom Navigation:** A persistent, frosted-glass or solid white bar with soft iconography and clear labels in both English and Bangla.