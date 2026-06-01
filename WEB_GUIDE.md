# Rokto AI — Next.js Web Frontend Implementation Plan

> **Date:** 2026-06-02  
> **Prepared for:** Teammate (frontend engineer)  
> **Scope:** Full Next.js web app replicating the Flutter mobile app functionality.  

---

## TL;DR — Can You Reuse the Same Backend?

**Partially yes, mostly no.**

| Backend Service | Reusable? | Notes |
|-----------------|-----------|-------|
| **Node.js notification backend** (`backend/`) | ✅ **Yes** | Can be extended to accept web FCM tokens and send push notifications to web browsers. |
| **Firebase Auth** | ✅ **Yes** | Same identity provider; web app uses `firebase/auth` JS SDK. |
| **Firestore (domain data)** | ⚠️ **Direct access required** | There is **no REST API** for blood requests, donors, hospitals, or inventory. The Flutter app talks directly to Firestore. The web app must do the same. |
| **MongoDB (app state)** | ❌ **No** | Workflow state, notifications, and staff are stored in MongoDB via the Flutter `MongoStorageService`. The web app should use Firestore or its own persistence layer instead. |

**Bottom line:** The web app is a **Firebase-first client** (just like Flutter). You will use the Firebase JS SDK for auth, data, and real-time subscriptions. The only backend you call via HTTP is the notification service for push tokens and broadcasts.

---

## Approach Options

Two valid architectural paths are presented below. Pick one before implementation starts.

### Option A: Client-Side Firebase (Recommended)
The Next.js app initializes Firebase on the client and talks directly to Firestore/Auth/FCM using the Firebase JS SDK, identical to how Flutter works.

**Pros:**
- Fastest to build — no API layer to maintain.
- Real-time `onSnapshot` works out of the box.
- Reuses existing Firestore security rules (`firestore.rules`).
- Zero backend work required beyond minor notification-backend tweaks.

**Cons:**
- Less SEO-friendly (data hydrates after auth init).
- Firebase Auth + SSR hydration requires careful handling.
- Business logic lives in the client.

### Option B: Hybrid — Next.js API Routes + Firebase Admin
Use Next.js API routes as a proxy: the client calls `fetch('/api/...')`, and the server uses `firebase-admin` to read/write Firestore.

**Pros:**
- Better security (service account rules, not client-side rules).
- Server-side rendering (SSR) possible for public/marketing pages.
- Easier to add server-side features later (e.g., rate limiting, caching).

**Cons:**
- **Much more work** — you must build a REST/GraphQL API for every screen.
- Real-time updates require WebSockets or polling (no Firestore snapshots on the server streaming to the client easily).
- The Flutter app cannot consume this API without a major refactor.

> **Recommendation:** Choose **Option A** for an MVP. If you later need public landing pages or admin dashboards with SEO, you can introduce Option B selectively for those routes without rewriting the whole app.

---

## Tech Stack (Option A — Recommended)

| Layer | Choice | Version |
|-------|--------|---------|
| Framework | Next.js (App Router) | ^15.x |
| Language | TypeScript | ^5.x |
| Styling | Tailwind CSS | ^4.x |
| UI Components | shadcn/ui | latest |
| Icons | Lucide React | latest |
| State (Server) | TanStack Query (React Query) | ^5.x |
| State (Client) | Zustand | ^5.x |
| Auth & Data | Firebase JS SDK | ^11.x |
| Forms | React Hook Form + Zod | latest |
| Notifications | Firebase Cloud Messaging (web) | ^11.x |
| Maps | Google Maps Embed / OpenStreetMap iframe | — |
| Voice AI | Web Speech API + Groq SDK | — |
| PWA | next-pwa (or manual service worker) | — |

---

## Project Structure

```
roktoai-web/
├── app/                              # Next.js App Router
│   ├── (auth)/                       # Auth group (no nav shell)
│   │   ├── login/page.tsx
│   │   ├── role-selection/page.tsx
│   │   └── patient-profile-setup/page.tsx
│   ├── (dashboard)/                  # Main app shell (with sidebar/nav)
│   │   ├── layout.tsx                # DashboardLayout with nav + role switcher
│   │   ├── home/page.tsx             # Role-based dashboard
│   │   ├── requests/page.tsx
│   │   ├── history/page.tsx
│   │   ├── profile/page.tsx
│   │   ├── notifications/page.tsx
│   │   ├── help/page.tsx
│   │   ├── donor/
│   │   │   ├── register/page.tsx
│   │   │   ├── accept-confirmation/page.tsx
│   │   │   ├── appointment/page.tsx
│   │   │   ├── completion/page.tsx
│   │   │   ├── history-detail/page.tsx
│   │   │   └── thalassemia-groups/page.tsx
│   │   ├── patient/
│   │   │   ├── active-request/page.tsx
│   │   │   ├── donor-tracking/page.tsx
│   │   │   ├── complete-request/page.tsx
│   │   │   ├── ai-matching/page.tsx
│   │   │   ├── thalassemia-care/page.tsx
│   │   │   └── thalassemia-groups/page.tsx
│   │   ├── hospital/
│   │   │   ├── create-request/page.tsx
│   │   │   ├── request-detail/page.tsx
│   │   │   ├── update-request/page.tsx
│   │   │   ├── donor-pool/page.tsx
│   │   │   ├── inventory-movement/page.tsx
│   │   │   ├── emergency-broadcast/page.tsx
│   │   │   ├── staff/page.tsx
│   │   │   ├── edit-profile/page.tsx
│   │   │   └── register/page.tsx
│   │   └── admin/
│   │       ├── login/page.tsx
│   │       ├── page.tsx
│   │       ├── donors/page.tsx
│   │       ├── patients/page.tsx
│   │       ├── hospitals/page.tsx
│   │       └── requests/page.tsx
│   ├── api/
│   │   └── notifications/
│   │       ├── register-token/route.ts   # Proxy to Node backend
│   │       └── workflow/route.ts         # Proxy to Node backend
│   ├── layout.tsx                    # Root layout with FirebaseProvider
│   ├── page.tsx                      # Splash / landing / redirect
│   └── globals.css
├── components/
│   ├── ui/                           # shadcn components
│   ├── layout/
│   │   ├── dashboard-layout.tsx
│   │   ├── app-sidebar.tsx
│   │   ├── bottom-nav.tsx            # Mobile bottom nav
│   │   ├── role-switcher.tsx
│   │   └── notification-badge.tsx
│   ├── shared/
│   │   ├── loading-skeleton.tsx
│   │   ├── error-state.tsx
│   │   ├── empty-state.tsx
│   │   ├── blood-group-badge.tsx
│   │   ├── status-chip.tsx
│   │   ├── progress-bar.tsx
│   │   └── stat-card.tsx
│   ├── forms/
│   │   ├── blood-group-select.tsx
│   │   ├── hospital-autocomplete.tsx
│   │   └── location-search.tsx
│   └── animations/
│       ├── stagger-container.tsx
│       └── pulse-ring.tsx
├── lib/
│   ├── firebase.ts                   # Firebase app init + auth + db + messaging
│   ├── auth.ts                       # Auth helpers (signIn, signOut, onAuthChange)
│   ├── api-client.ts                 # HTTP wrapper for notification backend
│   ├── utils.ts                      # cn() and helpers
│   └── constants.ts                  # Blood groups, validation limits, etc.
├── hooks/
│   ├── use-auth.ts                   # Returns current user + loading
│   ├── use-user-role.ts              # Returns + sets role (persisted in localStorage)
│   ├── use-user-profile.ts           # Fetches users/{uid} doc
│   ├── use-blood-requests.ts         # Firestore real-time subscription
│   ├── use-donor-profile.ts
│   ├── use-hospital-profile.ts
│   ├── use-notifications.ts
│   └── use-voice-ai.ts
├── stores/
│   └── workflow-store.ts             # Zustand store mirroring WorkflowState
├── types/
│   ├── models.ts                     # TypeScript interfaces (see Data Models)
│   └── enums.ts                      # UserRole, RequestProgress, DonorProgress, etc.
├── public/
│   ├── firebase-messaging-sw.js      # FCM service worker
│   ├── manifest.json                 # PWA manifest
│   └── icons/
├── middleware.ts                     # Protect routes based on auth + role
└── next.config.js
```

---

## Data Models (TypeScript Interfaces)

Mirror the Flutter models exactly so Firestore serialization stays compatible.

```typescript
// types/enums.ts
export enum UserRole { donor = 'donor', patient = 'patient', hospital = 'hospital' }
export enum RequestProgress {
  draft = 'draft', published = 'published', notified = 'notified',
  accepted = 'accepted', donorArrived = 'donorArrived',
  screeningFailed = 'screeningFailed', screeningPassed = 'screeningPassed',
  unitCollected = 'unitCollected', issuedToPatient = 'issuedToPatient',
  fulfilled = 'fulfilled', closed = 'closed',
}
export enum DonorProgress {
  available = 'available', accepted = 'accepted', checkedIn = 'checkedIn',
  screeningFailed = 'screeningFailed', donated = 'donated',
}
export enum HospitalVerificationStatus { pending = 'pending', verified = 'verified', rejected = 'rejected' }
export type Urgency = 'Critical' | 'High' | 'Normal' | 'Urgent' | 'High Priority' | 'Routine';

// types/models.ts
export interface AppUserProfile {
  uid: string;
  email: string | null;
  accountName: string | null;
  displayName: string | null;
  photoUrl: string | null;
  role: UserRole | null;
  patientProfileComplete: boolean;
}

export interface DonorProfile {
  uid: string;
  name: string;
  phone: string;
  bloodGroup: string;
  location: string;
  age: number;
  availabilityStatus: 'available' | 'unavailable' | string;
  totalDonations: number;
  completedDonations: number;
  acceptedRequests: number;
  totalRequests: number;
  avgResponseMinutes: number;
  monthsActive: number;
  reliabilityScore: number;
  impactScore: number;
  lastDonationDate: Date | null;
  nextEligibleDate: Date | null;
  medicalNotes: string | null;
  latitude: number | null;
  longitude: number | null;
}

export interface PatientProfile {
  uid: string;
  fullName: string;
  bloodGroup: string;
  contactNumber: string;
  address: string;
  primaryHospital: string;
  emergencyContact: string;
  isThalassemiaPatient: boolean;
  medicalNotes: string;
}

export interface HospitalProfile {
  id: string;
  hospitalName: string;
  email: string;
  phone: string;
  address: string;
  city: string;
  division: string;
  profileImage: string | null;
  location: { latitude: number; longitude: number } | null;
  verificationStatus: HospitalVerificationStatus;
  createdAt: Date | null;
  updatedAt: Date | null;
}

export interface WorkflowRequest {
  id: string;
  patientName: string;
  bloodGroup: string;
  unitsNeeded: number;
  urgency: string;
  deadline: string;
  ward: string;
  notes: string;
  unitsSecured: number;
  progress: RequestProgress;
  hospitalId: string | null;
  hospitalName: string;
  isPublic: boolean;
  createdBy: string | null;
  createdByRole: string | null;
  createdAt?: Date | null;
  updatedAt?: Date | null;
}

export interface DonationRecord {
  id: string;
  donorId: string;
  patientName: string;
  location: string;
  date: Date;
  status: string;
  responseTimeMinutes: number | null;
}

export interface InventoryMovement {
  bloodGroup: string;
  type: string;
  units: number;
  reason: string;
  linkedRequestId: string;
  createdAt?: Date;
}

export interface StaffMember {
  name: string;
  role: string;
  permission: string;
  active: boolean;
}

export interface AppNotification {
  id: string;
  title: string;
  body: string;
  createdAt: Date;
  audiences: UserRole[];
  type: string;
  requestId: string | null;
  route: string | null;
  read: boolean;
}
```

---

## Firebase Setup

### 1. Create a Web App in Firebase Console
- Go to Firebase Console → Project `roktoai` → Project settings → Add app → Web.
- Copy the config object (apiKey, authDomain, projectId, etc.).

### 2. Environment Variables
Create `.env.local`:
```
NEXT_PUBLIC_FIREBASE_API_KEY=
NEXT_PUBLIC_FIREBASE_AUTH_DOMAIN=
NEXT_PUBLIC_FIREBASE_PROJECT_ID=
NEXT_PUBLIC_FIREBASE_STORAGE_BUCKET=
NEXT_PUBLIC_FIREBASE_MESSAGING_SENDER_ID=
NEXT_PUBLIC_FIREBASE_APP_ID=
NEXT_PUBLIC_FIREBASE_MEASUREMENT_ID=

NEXT_PUBLIC_NOTIFICATION_BACKEND_URL=https://roktoai-backend-kn1w.vercel.app
NEXT_PUBLIC_GROQ_API_KEY=          # if exposing to client (see security note)
NEXT_PUBLIC_GROQ_MODEL=openai/gpt-oss-20b
```

> ⚠️ **Security:** `groqApiKey` is currently hardcoded in Flutter. For the web app, either proxy Groq calls through a Next.js API route (recommended) or use a scoped, revokable key.

### 3. Initialize Firebase (`lib/firebase.ts`)
```typescript
import { initializeApp, getApps } from 'firebase/app';
import { getAuth } from 'firebase/auth';
import { getFirestore } from 'firebase/firestore';
import { getMessaging, isSupported } from 'firebase/messaging';

const firebaseConfig = {
  apiKey: process.env.NEXT_PUBLIC_FIREBASE_API_KEY,
  authDomain: process.env.NEXT_PUBLIC_FIREBASE_AUTH_DOMAIN,
  projectId: process.env.NEXT_PUBLIC_FIREBASE_PROJECT_ID,
  storageBucket: process.env.NEXT_PUBLIC_FIREBASE_STORAGE_BUCKET,
  messagingSenderId: process.env.NEXT_PUBLIC_FIREBASE_MESSAGING_SENDER_ID,
  appId: process.env.NEXT_PUBLIC_FIREBASE_APP_ID,
};

const app = getApps().length === 0 ? initializeApp(firebaseConfig) : getApps()[0];
export const auth = getAuth(app);
export const db = getFirestore(app);

export const getFirebaseMessaging = async () => {
  if (typeof window !== 'undefined' && await isSupported()) {
    return getMessaging(app);
  }
  return null;
};
```

### 4. Firestore Security Rules
The existing `firestore.rules` already allow web clients (they check `request.auth != null`). No changes needed unless you want to restrict by user agent.

---

## Authentication Flow

| Step | Screen | Implementation |
|------|--------|----------------|
| 1 | **Splash** (`/`) | Show logo + loading. In `useEffect`, subscribe to `onAuthStateChanged`. If no user → `/login`. If user → fetch `users/{uid}` → decide `/role-selection`, `/patient-profile-setup`, or `/home`. |
| 2 | **Login** (`/login`) | "Sign in with Google" button using `signInWithPopup(auth, googleProvider)`. On success, call `upsertUserDocument()` in Firestore `users/{uid}`. |
| 3 | **Role Selection** (`/role-selection`) | Three cards (Donor / Patient / Hospital). Save selected role to `users/{uid}` (`role` field) and to `localStorage`. If patient → `/patient-profile-setup`. Else → `/home`. |
| 4 | **Patient Profile Setup** (`/patient-profile-setup`) | Form with validation. Save to `patient_profiles/{uid}` and set `patientProfileComplete: true` on `users/{uid}`. |
| 5 | **Protected Routes** | `middleware.ts` checks for Firebase auth cookie/session. Or use client-side route guards in `dashboard/layout.tsx` that redirect unauthenticated users to `/login`. |

### Google Sign-In Web Implementation
```typescript
import { GoogleAuthProvider, signInWithPopup } from 'firebase/auth';
import { auth } from '@/lib/firebase';

const provider = new GoogleAuthProvider();
export const signInWithGoogle = () => signInWithPopup(auth, provider);
```

### Auth Hook (`hooks/use-auth.ts`)
```typescript
export function useAuth() {
  const [user, setUser] = useState<User | null>(null);
  const [loading, setLoading] = useState(true);

  useEffect(() => {
    const unsub = onAuthStateChanged(auth, (u) => {
      setUser(u);
      setLoading(false);
    });
    return unsub;
  }, []);

  return { user, loading, isAuthenticated: !!user };
}
```

---

## Firestore Data Access Patterns

All data access is via Firestore JS SDK. Use TanStack Query to wrap Firestore subscriptions for caching and loading/error states.

### Pattern: Real-time Subscription Hook
```typescript
// hooks/use-blood-requests.ts
import { useEffect, useState } from 'react';
import { collection, query, where, onSnapshot, orderBy } from 'firebase/firestore';
import { db } from '@/lib/firebase';

export function useHospitalBloodRequests(hospitalId: string | null) {
  const [data, setData] = useState<WorkflowRequest[]>([]);
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState<Error | null>(null);

  useEffect(() => {
    if (!hospitalId) return;
    const q = query(
      collection(db, 'blood_requests'),
      where('hospitalId', '==', hospitalId),
      orderBy('createdAt', 'desc')
    );
    const unsub = onSnapshot(q, (snap) => {
      const requests = snap.docs.map(d => normalizeRequest(d.id, d.data()));
      setData(requests);
      setLoading(false);
    }, (err) => {
      setError(err);
      setLoading(false);
    });
    return unsub;
  }, [hospitalId]);

  return { data, loading, error };
}
```

### Firestore Collections & Queries

| Collection | Flutter Query | Web Equivalent |
|------------|---------------|----------------|
| `users/{uid}` | `.doc(uid).snapshots()` | `doc(db, 'users', uid)` + `onSnapshot` |
| `patient_profiles/{uid}` | `.doc(uid).snapshots()` | Same |
| `donor_profiles/{uid}` | `.doc(uid).snapshots()` | Same |
| `hospital_profiles/{uid}` | `.doc(uid).snapshots()` | Same |
| `blood_requests` | `where('hospitalId', ==, id)` or `where('isPublic', ==, true)` | Same |
| `blood_requests/{id}` | `.doc(id).get()` | `getDoc(doc(db, 'blood_requests', id))` |
| `donations` | `where('donorId', ==, uid).orderBy('date')` | Same |
| `hospital_profiles/{id}/inventory/stock` | `.doc('stock').snapshots()` | Same |
| `hospital_profiles/{id}/inventory_movements` | `.orderBy('createdAt')` | Same |

### Normalization Helpers
Firestore returns `Timestamp` objects. Convert them to JS `Date` in your mappers, and handle missing fields with defaults (just like Flutter's `fromMap` methods do).

---

## State Management Strategy

### TanStack Query (React Query)
Use for all **server state** (Firestore data):
- Blood requests
- User profiles
- Donor/hospital profiles
- Inventory
- Notifications

Benefits: caching, deduping, background refetching, error handling, loading states.

### Zustand
Use for **client state** that does not belong in Firestore:
- `workflowStore` — mirrors `WorkflowState` from Flutter (active request, donor progress, inventory cache, staff list). Persist to `localStorage` (not MongoDB).
- `uiStore` — sidebar open/close, filter chips, search text.
- `roleStore` — current active role (also persisted to `localStorage` for faster hydration).

> **Note:** The Flutter app persists workflow state to MongoDB. For the web MVP, `localStorage` is sufficient. If you need cross-device sync later, add a Firestore `workflow_states/{uid}` collection.

---

## UI / Component Strategy

### shadcn/ui Components to Install
```bash
npx shadcn add button card badge avatar dialog sheet
npx shadcn add input textarea select label form
npx shadcn add tabs table skeleton scroll-area
npx shadcn add dropdown-menu popover separator
npx shadcn add progress switch accordion
```

### Custom Components Needed
- `BloodGroupBadge` — colored badge for O+, A-, etc.
- `StatusChip` — urgency/status chips (Critical=red, Urgent=orange, etc.)
- `ProgressBar` — linear progress with labels (units secured / needed)
- `StatCard` — dashboard stat cards with icon + number
- `RequestCard` — blood request list item
- `DonorCard` — donor match card with score bar
- `InventoryGrid` — 4x4 blood group grid
- `RoleSwitcher` — three toggle buttons in drawer/header
- `AppSidebar` — collapsible sidebar with role-conditional links
- `BottomNav` — mobile bottom tab bar (4 tabs, role-aware)

### Responsive Layout
- **Mobile (< 768px):** Bottom navigation bar (4 tabs) + hamburger drawer.
- **Tablet/Desktop:** Left sidebar navigation (collapsible) + main content area.
- Admin dashboard: 2-column grid on mobile, 4-column on desktop.

### Theming
Map Flutter `AppColors` to Tailwind config or CSS variables:
```css
:root {
  --primary: #D32F2F;          /* Blood red */
  --primary-foreground: #FFFFFF;
  --secondary: #1976D2;
  --background: #FAFAFA;
  --surface: #FFFFFF;
  --error: #B00020;
}
```
Use `next-themes` if you plan to add dark mode later.

---

## Feature Implementation Order

Implement in this order. Each phase should be demo-able.

### Phase 1 — Foundation (Week 1)
- [ ] Next.js project scaffold + Tailwind + shadcn/ui
- [ ] Firebase init + env vars
- [ ] Auth hooks + Google Sign-In
- [ ] Splash screen + route guards
- [ ] Login page
- [ ] Role selection page
- [ ] Patient profile setup form
- [ ] Dashboard layout with sidebar + bottom nav
- [ ] Role switching in sidebar

### Phase 2 — Donor Flow (Week 2)
- [ ] Donor home dashboard
- [ ] Blood requests list + filters
- [ ] Request details + accept/decline
- [ ] Donor registration form
- [ ] Donation history + stats
- [ ] Donor profile + availability toggle
- [ ] Thalassemia donor groups

### Phase 3 — Patient Flow (Week 3)
- [ ] Patient home dashboard
- [ ] Create blood request form (with hospital autocomplete + location search)
- [ ] AI matching screen (top 5 donor matches)
- [ ] Active request tracking
- [ ] Patient history
- [ ] Thalassemia care plan

### Phase 4 — Hospital Flow (Week 4)
- [ ] Hospital dashboard (stats + inventory grid)
- [ ] Manage requests + create request
- [ ] Request detail + status updates
- [ ] Inventory management
- [ ] Inventory movements
- [ ] Staff management
- [ ] Emergency broadcast
- [ ] Hospital registration + profile

### Phase 5 — Shared & Admin (Week 5)
- [ ] Notification center
- [ ] Help center + FAQ accordion
- [ ] Voice AI interface (Web Speech API + Groq)
- [ ] Admin login gate
- [ ] Admin dashboard with counts
- [ ] Admin list views (donors, patients, hospitals, requests)

### Phase 6 — Polish & PWA (Week 6)
- [ ] Push notifications (FCM web)
- [ ] Service worker + PWA manifest
- [ ] Offline handling (TanStack Query `networkMode: 'offlineFirst'`)
- [ ] Loading skeletons on all screens
- [ ] Error states + retry buttons
- [ ] Empty states
- [ ] Animations (framer-motion for page transitions, staggered lists)
- [ ] E2E tests (Playwright)

---

## Notification Backend Integration

The existing Node backend can be reused for web push with minor additions.

### What You Need to Add to the Node Backend
1. **Accept `platform: 'web'`** in `POST /api/device-tokens`.
2. **No other changes are strictly required.** The broadcast endpoints work the same way.

### Web FCM Setup
1. Generate a VAPID key pair in Firebase Console → Cloud Messaging → Web Push certificates.
2. Add the VAPID public key to your web app env: `NEXT_PUBLIC_FIREBASE_VAPID_KEY`.
3. Register the service worker at `public/firebase-messaging-sw.js`:
```javascript
importScripts('https://www.gstatic.com/firebasejs/11.0.0/firebase-app-compat.js');
importScripts('https://www.gstatic.com/firebasejs/11.0.0/firebase-messaging-compat.js');
firebase.initializeApp({ /* same config */ });
const messaging = firebase.messaging();
messaging.onBackgroundMessage((payload) => {
  self.registration.showNotification(payload.notification.title, {
    body: payload.notification.body,
    icon: '/icon-192x192.png',
  });
});
```
4. In the app, request notification permission and get the token:
```typescript
const messaging = await getFirebaseMessaging();
if (messaging) {
  const token = await getToken(messaging, { vapidKey: VAPID_KEY });
  await fetch(`${BACKEND_URL}/api/device-tokens`, {
    method: 'POST',
    headers: { 'Content-Type': 'application/json' },
    body: JSON.stringify({ token, role: userRole, platform: 'web' }),
  });
}
```

### In-App Notifications
The Flutter app stores in-app notifications in MongoDB. For the web app, use a Firestore collection instead:
- Collection: `in_app_notifications/{uid}/items/{notificationId}`
- Schema: same as `AppNotification` above.
- Real-time unread count via `onSnapshot` query.

---

## Maps & Location

The Flutter app does **not** use embedded maps. It uses:
1. **Google Maps deep links** for directions (`https://www.google.com/maps/dir/?api=1&destination=lat,lng`).
2. **Nominatim (OpenStreetMap)** for geocoding/address search.

**Web equivalents:**
- Keep the same Nominatim fetch for address autocomplete.
- Replace Google Maps deep links with `https://www.google.com/maps/search/?api=1&query=lat,lng` or embed an `<iframe>` with Google Maps Embed API.
- For hospital selection autocomplete, query Firestore `hospital_profiles` where `hospitalNameLower >= query` (or use Algolia if performance becomes an issue).

---

## Voice AI

The Flutter app uses `speech_to_text` + Groq API.

**Web equivalent:**
- Use the **Web Speech API** (`window.SpeechRecognition` or `webkitSpeechRecognition`) for speech-to-text.
- Send transcript to Groq API (same endpoint: `https://api.groq.com/openai/v1/chat/completions`).
- **Important:** Do **not** expose the Groq API key to the client. Proxy through a Next.js API route (`app/api/ai/chat/route.ts`).

---

## Critical Implementation Notes

### 1. SSR + Firebase Auth Hydration
Firebase Auth is client-side only. To avoid hydration mismatches:
- Show a loading spinner in the initial server render.
- Use `useEffect` to initialize auth state on the client.
- Or use `next-firebase-auth` package (wrapper), but manual handling is often cleaner.

### 2. Firestore Indexes
Several queries require composite indexes. Create them in Firebase Console when you hit errors:
- `blood_requests`: `hospitalId` ascending + `createdAt` descending
- `blood_requests`: `isPublic` ascending + `createdAt` descending
- `donations`: `donorId` ascending + `date` descending
- `hospital_profiles/{id}/inventory_movements`: `createdAt` descending

### 3. Date Handling
Firestore `Timestamp` → JS `Date`. Serialize to ISO strings when sending to the notification backend.

### 4. Role-Aware Routing
The same URL (`/home`, `/requests`, `/history`, `/profile`) renders different content based on `UserRole`. Use a layout-level switch:
```typescript
// inside /home/page.tsx
const { role } = useUserRole();
if (role === 'donor') return <DonorHome />;
if (role === 'patient') return <PatientHome />;
return <HospitalDashboard />;
```

### 5. Blood Compatibility Logic
Replicate the Flutter `DonorService.compatibleDonorGroupsFor()` logic in a utility function:
```typescript
export function compatibleDonorGroupsFor(requestGroup: string): string[] {
  const map: Record<string, string[]> = {
    'O-': ['O-'],
    'O+': ['O-', 'O+'],
    'A-': ['O-', 'A-'],
    'A+': ['O-', 'O+', 'A-', 'A+'],
    'B-': ['O-', 'B-'],
    'B+': ['O-', 'O+', 'B-', 'B+'],
    'AB-': ['O-', 'A-', 'B-', 'AB-'],
    'AB+': ['O-', 'O+', 'A-', 'A+', 'B-', 'B+', 'AB-', 'AB+'],
  };
  return map[requestGroup] ?? [];
}
```

### 6. Admin Gate
The Flutter app uses a client-side password check (`AppConfig.adminPassword === 'admin'`). For the web app, use the same simple gate on `/admin/login` but plan to migrate to Firebase Custom Claims before production.

---

## Deployment

### Build & Deploy
```bash
# Local dev
npm run dev

# Production build
npm run build

# Deploy to Vercel
vercel --prod
```

### Environment Variables on Vercel
Add all `NEXT_PUBLIC_FIREBASE_*` variables and `NEXT_PUBLIC_NOTIFICATION_BACKEND_URL` to the Vercel dashboard.

### Firestore Rules
No changes needed for web deployment, but verify rules allow your web app's auth domain.

### PWA
Use `next-pwa` or manual Workbox configuration to enable installability on mobile browsers.

---

## Success Criteria

Before calling the web app "done," verify:
- [ ] Google Sign-In works on web.
- [ ] Role selection persists across reloads.
- [ ] Real-time updates appear without refresh (blood requests, inventory, notifications).
- [ ] All 3 role dashboards are functional.
- [ ] Workflow state machine (accept → check-in → screening → collect → fulfill → close) works end-to-end.
- [ ] Push notification tokens register with the Node backend.
- [ ] App is installable as PWA on Android/iOS.
- [ ] No console errors from Firebase Auth SSR mismatch.

---

## Appendix A: Minimal Backend Changes Required

To fully support the web app, make these small changes to the existing `backend/` project:

1. **In `src/handlers.js` → `registerDeviceToken()`:**
   - Accept `platform: 'web'` as a valid value (currently likely only `'android' | 'ios'`).

2. **In `src/handlers.js` → `sendDonorBroadcast()` / `sendWorkflowNotification()`:**
   - Ensure the FCM payload includes a `webpush` field for browser compatibility:
   ```javascript
   const message = {
     tokens: webTokens,
     notification: { title, body },
     webpush: {
       notification: {
         icon: 'https://roktoai.com/icon-192x192.png',
         click_action: route,
       },
       fcm_options: { link: route },
     },
     android: { ... },
     apns: { ... },
   };
   ```

3. **Add `web` to the `platform` enum/index in MongoDB** (or just store as string — no strict schema).

That is all. No new endpoints needed.

---

## Appendix B: File Mapping (Flutter → Next.js)

Use this when a teammate asks "where is the X screen from Flutter?"

| Flutter File | Next.js Route | Notes |
|--------------|---------------|-------|
| `screens/auth/splash_screen.dart` | `app/page.tsx` | Redirect logic only |
| `screens/auth/phone_login_screen.dart` | `app/(auth)/login/page.tsx` | Google Sign-In only |
| `screens/auth/role_selection_screen.dart` | `app/(auth)/role-selection/page.tsx` | |
| `screens/auth/patient_profile_setup_screen.dart` | `app/(auth)/patient-profile-setup/page.tsx` | |
| `screens/donor/donor_home_screen.dart` | `app/(dashboard)/home/page.tsx` | Rendered when role=donor |
| `screens/donor/requests_list_screen.dart` | `app/(dashboard)/requests/page.tsx` | |
| `screens/donor/request_details_screen.dart` | `app/(dashboard)/home/request-details/page.tsx` | |
| `screens/donor/donation_history_screen.dart` | `app/(dashboard)/history/page.tsx` | |
| `screens/donor/donor_profile_screen.dart` | `app/(dashboard)/profile/page.tsx` | |
| `screens/patient/patient_home_screen.dart` | `app/(dashboard)/home/page.tsx` | Rendered when role=patient |
| `screens/patient/create_request_screen.dart` | `app/(dashboard)/requests/page.tsx` | Or a separate route |
| `screens/patient/ai_matching_screen.dart` | `app/(dashboard)/patient/ai-matching/page.tsx` | |
| `screens/hospital/hospital_dashboard_screen.dart` | `app/(dashboard)/home/page.tsx` | Rendered when role=hospital |
| `screens/hospital/manage_requests_screen.dart` | `app/(dashboard)/requests/page.tsx` | |
| `screens/hospital/hospital_inventory_screen.dart` | `app/(dashboard)/history/page.tsx` | |
| `screens/admin/admin_dashboard_screen.dart` | `app/(dashboard)/admin/page.tsx` | |
| `screens/notifications/notification_center_screen.dart` | `app/(dashboard)/notifications/page.tsx` | |
| `screens/shared/help_center_screen.dart` | `app/(dashboard)/help/page.tsx` | |
| `services/ai/voice_ai_service.dart` | `hooks/use-voice-ai.ts` + `app/api/ai/chat/route.ts` | |
| `providers/workflow_provider.dart` | `stores/workflow-store.ts` | Zustand equivalent |
| `providers/notification_provider.dart` | `hooks/use-notifications.ts` | Firestore-based |
