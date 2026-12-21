# Firebase cloud backup — setup (Rishabh ke steps)

Code ready hai: optional Google login, unique username, backup/restore.
Jab tak ye steps nahi hote, app bilkul offline chalegi — crash nahi
hoga, login screen sirf "not set up yet" bolegi aur Skip chalega.

Project: **fynn-43a04** · Package: **com.rishabhsharma.fynn**

## Steps (Firebase console, ~10 minute)

1. https://console.firebase.google.com → project **fynn-43a04** kholo.
2. **Add app → Android** → package name `com.rishabhsharma.fynn`,
   app nickname `Fynn`. SHA-1 certificate fingerprint bhi dalo
   (Google sign-in ke liye zaroori hai):
   - Debug keystore SHA-1: `keytool -list -v -keystore ~/.android/debug.keystore -alias androiddebugkey -storepass android`
   - Release keystore ka SHA-1 bhi add karo (jis key se APK sign hota hai).
3. **google-services.json** download karke `android/app/` me rakho.
   (Ye file secret nahi hai, par repo me dalna hai ya nahi — release
   ke time decide karenge. Abhi ke build config me Firebase values
   `--dart-define` secrets se aati hain, wahi route chalega.)
4. Left menu **Build → Authentication → Get started → Sign-in method
   → Google → Enable** → support email chuno → Save.
5. **Build → Firestore Database → Create database** → Production mode
   → location `asia-south1` (Mumbai) → Enable.
6. Firestore → **Rules** tab → repo ki `firestore.rules` file ka pura
   content paste karo → **Publish**.
7. Project settings (gear icon) → **Your apps** → Android app se ye
   values GitHub repo secrets me dalo (jo pehle se hain wo update karo):
   - `FIREBASE_API_KEY`, `FIREBASE_APP_ID`,
     `FIREBASE_MESSAGING_SENDER_ID`, `FIREBASE_PROJECT_ID=fynn-43a04`,
     `FIREBASE_STORAGE_BUCKET`
   - `GOOGLE_SERVER_CLIENT_ID` = Authentication → Sign-in method →
     Google → **Web SDK configuration** me dikhne wala Web client ID.
8. CI build command me dart-defines pass hone chahiye (analytics ke
   liye pehle se hain; `GOOGLE_SERVER_CLIENT_ID` naya add karna hai).

## Uske baad kya hoga

- Settings → **Cloud backup** → Continue with Google → login.
- Pehli baar login par: local username claim hoga (free ho to),
  cloud + phone ka data merge hoga (kuch delete nahi hota), fir
  backup upload hoga.
- Naya phone / uninstall ke baad reinstall: username screen par
  **"Already have an account? Sign in to restore"** → login →
  username, photo, streak, XP, progress, bookmarks wapas.
- Username unique: do user ka same username nahi ho sakta
  (case-insensitive — `Rishabh_hx` = `rishabh_hx`).
- Update par local data pehle ki tarah safe hai; cloud sirf extra
  safety hai. Skip karne par app pehle jaisi offline chalegi.

## Data kahan jata hai

Firestore me sirf do jagah: `users/{uid}` (sirf wahi user padh/likh
sakta hai) aur `usernames/{name}` (unique claim). Rules
`firestore.rules` me hain — koi doosra user kisi ka backup nahi
padh sakta, username claim chura nahi sakta.
