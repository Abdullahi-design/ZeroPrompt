---
name: firebase
description: Firebase development including Firestore, Auth, Cloud Functions, Storage, and Hosting. Auto-loads when detecting firebase.json, firestore.rules, or firebase imports. Covers security rules, data modeling, cost management, and Cloud Functions patterns.
allowed-tools: Read, Write, Bash(firebase:*), Bash(npm:*), Grep, Glob
---

# Firebase Development

## Firestore Data Modeling

- **Denormalization is expected.** Duplicate data across collections to optimize for reads.
- Design your data model around your UI queries — ask "what screens need what data?" first.
- Use subcollections for 1:N relationships where the child is always accessed via the parent.
- Use root-level collections when entities need independent querying.
- Keep documents small (<1MB limit, but aim for <10KB for performance).
- Use maps for structured data within a document; use arrays sparingly (no querying into array elements).

## Security Rules

- **Write security rules BEFORE writing data access code.** Rules are your real authorization layer.
- **Never use `allow read, write: if true;`** — not even in development. Use Auth-based rules from the start.
- Test rules with the Firebase Emulator Suite before deploying.
- Common pattern:
  ```
  match /users/{userId} {
    allow read: if request.auth != null;
    allow write: if request.auth.uid == userId;
  }
  ```
- Validate data shape in rules: check required fields, types, and string lengths.
- Use custom claims for role-based access (admin, editor, viewer).

## Cloud Functions

- **Always handle errors** — unhandled promise rejections crash the function instance.
- Set explicit memory and timeout limits: `runWith({ timeoutSeconds: 60, memory: '256MB' })`.
- Avoid cold start overhead: keep imports minimal, lazy-load heavy dependencies.
- Use `onCall` for authenticated client calls, `onRequest` for webhooks/external HTTP.
- Idempotency: design functions to handle duplicate invocations safely (Firestore triggers can fire more than once).
- Log structured data with `functions.logger` — not `console.log`.

## Cost Management

- **Avoid unbounded queries.** Always use `.limit()` — a missing limit on a growing collection will bankrupt you.
- Use pagination (`startAfter`, `limit`) for lists — never load entire collections.
- Minimize real-time listeners. Use `getDoc`/`getDocs` for data that doesn't need live updates.
- Composite indexes: create them intentionally. Check the Firebase console for auto-suggested indexes.
- Monitor usage in the Firebase console — set budget alerts.

## Local Development

- **Always use the Firebase Emulator Suite for local development:**
  ```bash
  firebase emulators:start
  ```
- Configure your app to connect to emulators in development:
  ```js
  if (location.hostname === 'localhost') {
    connectFirestoreEmulator(db, 'localhost', 8080);
    connectAuthEmulator(auth, 'http://localhost:9099');
  }
  ```
- Seed emulator data with export/import or initialization scripts.
- Test security rules against the emulator before deploying.

## Deployment

- Be explicit about what you deploy:
  - `firebase deploy --only functions` — deploy Cloud Functions only
  - `firebase deploy --only firestore:rules` — deploy Firestore rules only
  - `firebase deploy --only hosting` — deploy hosting only
  - `firebase deploy` — deploys everything (use with caution)
- Use `firebase deploy --only functions:functionName` to deploy a single function.
- Always run `firebase emulators:start` and test before deploying to production.
- Use Firebase preview channels for staging: `firebase hosting:channel:deploy staging`.
