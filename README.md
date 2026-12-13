# 📱 AgVision Two Scanner — Mobile Packhouse & Produce Grading App

![Platform](https://shields.io/badge/platform-flutter-blue)
![Flutter](https://shields.io/badge/Flutter-Flutter%20App-red)
![Supabase](https://shields.io/badge/supabase-gray?logo=supabase&style=for-the-badge)
![Release](https://shields.io/badge/github-repo-green?logo=github)

**AgVision Two Scanner** is the companion Android application for the **AgVision Two** AgriTech ecosystem. Designed for fast-paced packhouse floors and mandi intake stations, it lets floor operators log produce batches, record crate counts and weights, capture inspection photos, and sync instantly with the manager's web dashboard.

---

## 📥 Download & Install (Android)

1. Visit the **AgVision Two** web portal Home page and tap **Download Android App (`AgVision_Two_v1.0.0.apk`)**, or download directly from [GitHub Releases](https://github.com).
2. Open the downloaded **27.3 MB** APK file on your Android device (`arm64-v8a`).
3. Allow installation from your browser if prompted, then sign in using the operator credentials created in your packhouse dashboard.

---

## ✨ Key Features

* **Operator Authentication:** Secure tenant-bound login linked directly to the parent packhouse organization.
* **Fast Floor Logging:** Rapid entry for crop type, quality grade, crate count, and weight measurements.
* **Camera Inspection Capture:** Capture produce batch photos on-device with automated 30-day cloud retention policies to stay free-tier friendly.
* **Instant Cloud Sync:** Pushes scan records directly to Supabase so packhouse managers see live PKR/USD valuations immediately on Vercel.
* **Lightweight Release Build:** Built specifically for modern Android phones (`arm64-v8a`) at **27.3 MB** for fast downloads even on mobile data.

---

## 📸 App Screenshots

| Operator Login | Produce Scan & Camera | Scan History PKR |
| :---: | :---: | :---: |
| ![Login Screen](./screenshots/login.jpeg) | ![Scanner Screen](./screenshots/scan_diagram.jpg) | ![History Screen](./screenshots/scan-history-pkr.jpeg) |
| Scan Produce | Scan History USD | Rate Crate |
| ![Scan Produce](./screenshots/scan-produce.jpeg) | ![Scanner Screen](./screenshots/scan-history-usd.jpeg) | ![History Screen](./screenshots/rate-crate.jpeg) |
| Rate KG | Scan History PKR| Splash |
| ![rate KG](./screenshots/rate-KG.jpeg) | ![Scan History](./screenshots/scan-history-pkr.jpeg) | ![Splash Screen](./screenshots/splash_screen.jpg) |



---

## 🛠️ Tech Stack

* **Framework:** Flutter (Dart)
* **Architecture:** Clean state management & modular service layer
* **Backend:** Supabase (Auth, PostgreSQL, Storage)

---

## ⚙️ Build From Source

1. **Clone the repository:**
   ```bash
   git clone https://github.com/prosyssolutions-com-pk/agvision-two-mobile.git
   cd agvision-two-mobile

   ```

2. **Install Flutter packages:**
   ```bash
   flutter pub get
   ```

3. **Run in debug mode:**
   ```bash
   flutter run
   ```

4. **Build the lightweight `arm64-v8a` release APK:**
   ```bash
   flutter build apk --release --target-platform android-arm64
   ```
   The compiled APK will be generated at `build/app/outputs/flutter-apk/app-release.apk`.
