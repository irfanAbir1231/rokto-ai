# AI-Powered Blood Donation Platform (Bangladesh) - Design Document

## 1. Global Navigation Structure
- **Donor Nav:** [ Home ] [ Requests ] [ History ] [ Profile ]
- **Patient Nav:** [ Home ] [ Create Request ] [ Status ] [ Profile ]

## 2. Auth Flow
- **Splash Screen:** Logo, tagline, loader.
- **Phone Login:** Phone input, "Send OTP" button, EN/BN language toggle.
- **OTP Verify:** 6-digit input, timer, "Verify" button.
- **Role Selection:** Cards for Donor, Patient/Guardian, Hospital.

## 3. Donor Flow
- **Donor Home:** Greeting, availability toggle (Green), next eligible card, AI insight card, urgent requests list with Match Score.
- **Requests List:** Filters (group, distance, urgency), request cards.
- **Request Details:** Hospital info, map preview, Accept/Decline.
- **Donation History:** Past donations, impact score stats.
- **Donor Profile:** Blood group, reliability score, last donation date.

## 4. Patient Flow
- **Patient Home:** "Create Blood Request" button, active requests.
- **Create Request:** Form for blood group, units, urgency, hospital.
- **AI Matching Result:** Ranked donor list with match percentages.
- **Request Status:** Timeline of the request progress.

## 5. Thalassemia Mode
- **Patient Profile (Extended):** Frequency (e.g., every 14 days), assigned donor pool.

## 6. Voice UI
- **Global Mic Button:** Opens a bottom sheet with mic animation and status text.

## Design System
- **Colors:** Primary Red (#E53935), Secondary White, Accent Green.
- **Style:** Soft cards, 16px rounded corners, minimal shadows.
- **Language:** Dual-language support (EN/BN).