---
name: Event Horizon
colors:
  surface: '#fdf7ff'
  surface-dim: '#ded8e0'
  surface-bright: '#fdf7ff'
  surface-container-lowest: '#ffffff'
  surface-container-low: '#f8f2fa'
  surface-container: '#f2ecf4'
  surface-container-high: '#ece6ee'
  surface-container-highest: '#e6e1e8'
  on-surface: '#1c1b20'
  on-surface-variant: '#4d444d'
  inverse-surface: '#322f35'
  inverse-on-surface: '#f5eff7'
  outline: '#7f747e'
  outline-variant: '#d0c2ce'
  surface-tint: '#7e4a8a'
  primary: '#7e4a8a'
  on-primary: '#ffffff'
  primary-container: '#ce93d8'
  on-primary-container: '#592865'
  inverse-primary: '#efb1f9'
  secondary: '#006398'
  on-secondary: '#ffffff'
  secondary-container: '#6cbdfe'
  on-secondary-container: '#004b75'
  tertiary: '#006a63'
  on-tertiary: '#ffffff'
  tertiary-container: '#4fb8ae'
  on-tertiary-container: '#004540'
  error: '#ba1a1a'
  on-error: '#ffffff'
  error-container: '#ffdad6'
  on-error-container: '#93000a'
  primary-fixed: '#fdd6ff'
  primary-fixed-dim: '#efb1f9'
  on-primary-fixed: '#340141'
  on-primary-fixed-variant: '#643370'
  secondary-fixed: '#cde5ff'
  secondary-fixed-dim: '#94ccff'
  on-secondary-fixed: '#001d32'
  on-secondary-fixed-variant: '#004b74'
  tertiary-fixed: '#8ef4e9'
  tertiary-fixed-dim: '#71d7cd'
  on-tertiary-fixed: '#00201d'
  on-tertiary-fixed-variant: '#00504a'
  background: '#fdf7ff'
  on-background: '#1c1b20'
  surface-variant: '#e6e1e8'
typography:
  display-lg:
    fontFamily: Plus Jakarta Sans
    fontSize: 57px
    fontWeight: '400'
    lineHeight: 64px
    letterSpacing: -0.25px
  headline-lg:
    fontFamily: Plus Jakarta Sans
    fontSize: 32px
    fontWeight: '600'
    lineHeight: 40px
  headline-md:
    fontFamily: Plus Jakarta Sans
    fontSize: 28px
    fontWeight: '600'
    lineHeight: 36px
  headline-sm:
    fontFamily: Plus Jakarta Sans
    fontSize: 24px
    fontWeight: '500'
    lineHeight: 32px
  title-lg:
    fontFamily: Plus Jakarta Sans
    fontSize: 22px
    fontWeight: '500'
    lineHeight: 28px
  title-md:
    fontFamily: Plus Jakarta Sans
    fontSize: 16px
    fontWeight: '600'
    lineHeight: 24px
    letterSpacing: 0.15px
  body-lg:
    fontFamily: Plus Jakarta Sans
    fontSize: 16px
    fontWeight: '400'
    lineHeight: 24px
    letterSpacing: 0.5px
  body-md:
    fontFamily: Plus Jakarta Sans
    fontSize: 14px
    fontWeight: '400'
    lineHeight: 20px
    letterSpacing: 0.25px
  label-lg:
    fontFamily: Plus Jakarta Sans
    fontSize: 14px
    fontWeight: '500'
    lineHeight: 20px
    letterSpacing: 0.1px
  label-md:
    fontFamily: Plus Jakarta Sans
    fontSize: 12px
    fontWeight: '500'
    lineHeight: 16px
    letterSpacing: 0.5px
  headline-lg-mobile:
    fontFamily: Plus Jakarta Sans
    fontSize: 28px
    fontWeight: '600'
    lineHeight: 36px
rounded:
  sm: 0.25rem
  DEFAULT: 0.5rem
  md: 0.75rem
  lg: 1rem
  xl: 1.5rem
  full: 9999px
spacing:
  base: 8px
  margin-mobile: 16px
  margin-tablet: 24px
  margin-desktop: 64px
  gutter: 16px
  stack-sm: 4px
  stack-md: 12px
  stack-lg: 24px
---

## Brand & Style
The brand personality is community-centric, organized, and vibrantly social. This design system adopts a **Corporate / Modern** aesthetic, heavily influenced by Material Design 3 (M3) principles, to ensure a high level of usability and familiarity.

The UI aims to evoke a sense of "planned serendipity"—making the act of discovering and sharing events feel effortless and joyful. We lean into a clean, systematic approach with plenty of white space to prioritize event content, while using soft rounded forms and subtle tonal shifts to maintain an approachable, friendly character. The target audience ranges from casual socializers to professional event organizers who require a reliable yet inviting platform.

## Colors
The palette is rooted in the soft Primary Purple and Secondary Blue provided, extended into a full M3-compliant tonal system. 

The **Primary Purple** acts as the core brand signifier, used for high-emphasis states and key action components like Floating Action Buttons (FABs). The **Secondary Blue** provides a calming counterpoint, ideal for informational chips, badges, and secondary navigation elements. 

The design system utilizes **Tonal Containers**:
- **Primary Container**: A light lavender tint used for active states or highlighted event cards.
- **Surface**: A near-white neutral with a subtle violet hint to keep the interface feeling cohesive and modern.
- **On-Surface**: Deep charcoal tones (not pure black) ensure high legibility while maintaining the "soft" visual direction.

## Typography
We use **Plus Jakarta Sans** across all levels to achieve a welcoming, optimistic, and highly readable look. 

The hierarchy follows a strict scale to manage density in event listings. **Headlines** utilize semi-bold weights to command attention for event titles, while **Body** text remains slightly tracked out for maximum legibility on mobile screens. **Label** styles are reserved for metadata (dates, locations, attendee counts) and use a medium weight to stand out against the body text. 

For mobile devices, the largest headlines scale down to prevent awkward line breaks, ensuring the event titles remain the focal point of the viewport.

## Layout & Spacing
The design system employs a **fluid 8px baseline grid**. This ensures all components—from small icons to large cards—align to a consistent rhythmic scale.

**Mobile First Strategy:**
- **Layout**: A 4-column fluid grid for mobile with 16px outer margins. 
- **Reflow**: As the screen scales to Tablet (8-column) and Desktop (12-column), content containers remain centered with a maximum width of 1200px to maintain readability.
- **Vertical Rhythm**: Use `stack-md` (12px) for spacing between related elements within a card and `stack-lg` (24px) for spacing between separate sections or card groups.

## Elevation & Depth
This design system utilizes **Tonal Layers** combined with **Ambient Shadows** to define hierarchy. 

We move away from heavy dropshadows in favor of M3's "Surface Tint" approach. As elements "rise" in elevation, they receive a stronger overlay of the primary color on the surface.
- **Level 0 (Flat)**: Background and standard page areas.
- **Level 1 (Card Default)**: Minimal elevation with a 2% primary tint and a very soft, diffused shadow (Blur: 4px, Y: 2px, Opacity: 0.05).
- **Level 2 (Hover/Active Card)**: 5% primary tint with a slightly more pronounced shadow.
- **Level 3 (FAB / Dialogs)**: 8% primary tint, creating clear separation from the background.

Background blurs (Glassmorphism) are used exclusively for the Bottom Navigation Bar and Top App Bar to provide context of the content scrolling beneath them.

## Shapes
The shape language is notably **Rounded**, prioritizing user comfort and a friendly atmosphere. 

- **Small Components**: Buttons and Input fields use a 12px radius.
- **Medium Components**: Cards and Bottom Sheets use a 16px radius (`rounded-lg`).
- **Large Components**: Floating Action Buttons and Featured event banners use a 24px-28px radius (`rounded-xl`).
- **Pill Shapes**: Used for informational chips, status indicators, and the search bar to distinguish them from actionable buttons.

## Components

### Buttons & FABs
- **Primary FAB**: Large, pill-shaped or rounded-square (28px), using the Primary Purple. It sits at Elevation Level 3.
- **Filled Buttons**: High-emphasis actions (e.g., "Join Event"). Rounded corners (12px).
- **Tonal Buttons**: Lower emphasis, using the Primary Container color with On-Primary Container text.

### Cards
- **Event Cards**: Use Elevation Level 1. They feature a full-bleed image at the top with a 16px internal padding for content below. The title is set in `title-md`.
- **Subtle Shadows**: Shadows should be tinted with a hint of the primary purple (#CE93D8) at 5% opacity to avoid a "dirty" grey look.

### Input Fields
- **Filled Text Fields**: Use the `surface-variant` background with a thick bottom stroke. Rounded top corners (8px). Focused state uses the Primary Purple for the stroke.

### Lists & Navigation
- **Bottom Navigation**: Essential for the mobile-first approach. Uses active indicator pills around icons. Semi-transparent background with a 20px backdrop blur.
- **Chips**: Used for event categories (e.g., "Music", "Tech"). Pill-shaped, using the Secondary Blue container for active states.

### Checkboxes & Radios
- Uses the Primary Purple for the selected state. Icons within these components should follow a soft, rounded geometric style.