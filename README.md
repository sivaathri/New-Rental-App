# Rental App Ecosystem — Setup & Run Guide

This repository contains four applications that work together for the vehicle rental platform:

| Folder | Stack | Purpose | Default Port / URL |
| :--- | :--- | :--- | :--- |
| `server/` | Node.js, Express 5, MySQL (`mysql2`) | REST API, file uploads (`public/uploads`), and auto-table initialization | `http://localhost:5000` |
| `client/` | React 19, Vite 8, Tailwind CSS 3 | Web portal for **Vehicle Owners** (`/`, `/register`, `/dashboard`) and **Master Admin** (`/admin`) | `http://localhost:5173` (`vite --host`) |
| `Vehicels_Rent_Software/` | React 19, Vite 8, Tailwind CSS 4 | **User Web Storefront** to browse/filter vehicles, view favorites, and check enquiry history | `http://localhost:5173` (or `5174` if `client` is running) |
| `user-app/` | React Native, Expo (`~54.0.0`) | **User Mobile App** for renters (browse vehicles, map view, favorites, service directory, history) | Expo Metro bundler (`expo start`) |

---

## Prerequisites

- **Node.js** and **npm**
- **MySQL** server (e.g., MySQL Community Server or XAMPP) running locally
- **Expo Go** app on your Android/iOS device (or an Android Emulator / iOS Simulator) to run `user-app/`

---

## 1. Configure & Run `server` (Backend API)

> Start the backend server **first**, because `client`, `Vehicels_Rent_Software`, and `user-app` all depend on it.

1. Make sure **MySQL** is running.
2. Open a terminal and navigate to `server`:
   ```bash
   cd server
   npm install
   ```
3. **(Optional) Configure environment variables** by creating a `server/.env` file (`server/db.js`, `server/index.js`, and auth modules fall back to the defaults shown below if `.env` is omitted):
   ```env
   PORT=5000
   DB_HOST=localhost
   DB_USER=root
   DB_PASSWORD=
   DB_NAME=rental_db
   JWT_SECRET=secret
   ```
4. **Create the MySQL database (`rental_db`) and tables**:
   - **Recommended (imports the full schema including all columns used by routes):**
     ```bash
     mysql -u root -p < schema.sql
     ```
     *(Or import `server/schema.sql` using phpMyAdmin / MySQL Workbench.)*
   - **Alternative (empty DB via script, tables auto-created on server startup):**
     If your local MySQL uses `host: localhost`, `user: root`, and an empty password:
     ```bash
     node setup-db.js
     ```
     *(If your MySQL uses a password or custom user, create the database manually in MySQL with `CREATE DATABASE IF NOT EXISTS rental_db;` and set the matching values in `server/.env`.)*
5. **Start the server**:
   ```bash
   npm start
   ```
   > **Note:** `npm run dev` runs `nodemon index.js`, which requires `nodemon` to be installed globally (or run `npx nodemon index.js`) since `nodemon` is not listed in `server/package.json`.

   On startup, `server/index.js` runs `initializeDB()` to create the required tables (`users`, `verifications`, `vehicles`, `vehicle_media`, `subscriptions`, `vehicle_master`, `vehicle_calls`, `vehicle_reviews`, `services`, `service_enquiries`, `user_favorites`) and listens on port `5000`.

---

## 2. Update API Base URLs (Important for Local / LAN Testing)

Before starting the frontend apps, verify the backend URL they point to:

- **`client/`** currently has `http://192.168.0.157:5000` hardcoded in:
  - `client/src/api.js`
  - `client/src/pages/Login.jsx`
  - `client/src/pages/AdminLogin.jsx`
  - `client/src/pages/AdminPanel.jsx`
  - `client/src/pages/Dashboard.jsx`

  Update `192.168.0.157:5000` to `localhost:5000` (same machine) or `<YOUR_PC_LAN_IP>:5000` (if opening on another device). *(Note: `client/replace_ip.py` is an older helper script that performed an IP replacement; check its `target_dir` before using it.)*

- **`user-app/`** currently has `http://192.168.0.157:5000` hardcoded in:
  - `user-app/src/constants/api.js` (`API_URL` and `IMAGE_BASE_URL`)
  - `user-app/src/screens/RentalCarScreen.jsx`
  - `user-app/src/screens/RentalFavoritesScreen.jsx`
  - `user-app/src/screens/RentalHistoryScreen.jsx`
  - `user-app/src/screens/ServiceDirectoryScreen.jsx`
  - `user-app/src/screens/VehicleDetails.jsx`

  Replace `192.168.0.157` with your computer's local Wi-Fi/LAN IP (run `ipconfig` on Windows to find your IPv4 address) so your phone running Expo Go can reach the backend. *(For an Android Emulator, use `10.0.2.2:5000`.)*

- **`Vehicels_Rent_Software/`** points to `http://localhost:5000` in:
  - `Vehicels_Rent_Software/src/api.js`

  Update `API_BASE_URL` here if you want to access it from another device on the network.

---

## 3. Run `client` (Owner & Admin Web Portal)

1. Open a new terminal:
   ```bash
   cd client
   npm install
   npm run dev
   ```
2. Vite starts with `--host` enabled (typically on `http://localhost:5173` and your LAN IP).
3. Available routes:
   - `/` — Sign In
   - `/register` — Vehicle Owner Registration Flow
   - `/dashboard` — Vehicle Owner Dashboard
   - `/admin` — Master Admin Panel

Other scripts in `client/`:
- `npm run build` — Production build
- `npm run preview` — Preview production build
- `npm run lint` — Run ESLint

---

## 4. Run `Vehicels_Rent_Software` (User Web Storefront)

1. Open a new terminal:
   ```bash
   cd Vehicels_Rent_Software
   npm install
   npm run dev
   ```
2. By default, Vite uses port `5173`. If `client/` is already running on `5173`, Vite will automatically pick the next free port (e.g. `http://localhost:5174`), or you can specify a port explicitly:
   ```bash
   npm run dev -- --port 5174
   ```
3. Available routes:
   - `/` — Home (browse, search, and filter approved vehicles)
   - `/about` — About Us
   - `/contact` — Contact
   - `/favorites` — Saved Favorites
   - `/history` — Vehicle Call/Enquiry History

Other scripts in `Vehicels_Rent_Software/`:
- `npm run build` — Production build
- `npm run preview` — Preview production build
- `npm run lint` — Run ESLint

---

## 5. Run `user-app` (Expo Mobile App)

1. Ensure your mobile device and development PC are on the **same Wi-Fi network** and that the API URLs in `user-app/src/` match your PC's IPv4 address.
2. Open a new terminal:
   ```bash
   cd user-app
   npm install
   npm start
   ```
3. Launch on your target platform:
   - **Physical Device (Expo Go):** Scan the QR code shown in the terminal using Expo Go (Android) or the Camera app (iOS).
   - **Android Emulator:** Press `a` in the Expo terminal or run `npm run android`.
   - **iOS Simulator (macOS):** Press `i` in the Expo terminal or run `npm run ios`.
   - **Web Preview:** Press `w` in the Expo terminal or run `npm run web`.

---

## Development Login & Mock OTP Credentials

From `server/routes/auth.js`:

- **User OTP Login (`/api/auth/send-otp` & `/api/auth/verify-otp`):**
  - Mock OTP is always `123456`.
  - New users must register first (e.g., via the signup modal in `Vehicels_Rent_Software` or `/api/auth/register`).
- **Master Admin Login (`/admin` in `client/`):**
  - **Admin ID:** `123456`
  - **Master Password:** `123456`

---

## Quick Start (All 4 Projects Together)

Open 4 separate terminals from the repository root (`New-Rental-App`):

```bash
# Terminal 1 — Backend API (Port 5000)
cd server
npm install
node setup-db.js
npm start

# Terminal 2 — Owner & Admin Web Portal (Port 5173)
cd client
npm install
npm run dev

# Terminal 3 — User Web Storefront (Port 5174)
cd Vehicels_Rent_Software
npm install
npm run dev -- --port 5174

# Terminal 4 — User Mobile App (Expo)
cd user-app
npm install
npm start
```
