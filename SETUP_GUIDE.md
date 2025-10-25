# IndexOne - Complete Setup Guide

## 🎯 Overview

IndexOne is now configured with:
- ✅ **Flutter Mobile App** (iOS & Android only)
- ✅ **Node.js + TypeScript Backend** with Privy authentication
- ✅ **PostgreSQL Database** (Supabase recommended)
- 🚧 **Privy Authentication** (requires configuration)
- 🚧 **DFlow Integration** (TODO)

---

## 📱 Flutter App Setup

### 1. Install Dependencies

```bash
cd /home/shubh/Desktop/IndexOne/frontend
flutter pub get
```

### 2. Configure Privy App ID

Edit `frontend/lib/services/privy_service.dart` and replace:
```dart
static const String _privyAppId = 'YOUR_PRIVY_APP_ID';
```

With your actual Privy App ID from https://dashboard.privy.io

### 3. Configure Backend URL

Edit `frontend/lib/services/privy_service.dart` and update:
```dart
Uri.parse('http://localhost:3000/api/auth/privy-login')
```

To your production backend URL when deploying.

### 4. Run the App

```bash
# List available devices
flutter devices

# Run on Android device
flutter run -d <device-id>

# Or run on iOS (requires Mac)
flutter run -d <ios-device-id>
```

---

## 🔧 Backend Setup

### 1. Install Dependencies

```bash
cd backend
npm install
```

### 2. Setup PostgreSQL Database

#### Option A: Using Supabase (Recommended)

1. Create account at https://supabase.com
2. Create new project
3. Go to SQL Editor
4. Run the schema from `backend/src/db/schema.sql`
5. Copy your connection details

#### Option B: Local PostgreSQL

```bash
# Install PostgreSQL
sudo apt install postgresql

# Create database
createdb indexone

# Run schema
psql indexone < src/db/schema.sql
```

### 3. Configure Environment Variables

```bash
cd backend
cp .env.example .env
```

Edit `.env` and fill in:

```env
# Database
DATABASE_URL=postgresql://user:password@host:5432/indexone

# Privy (Get from https://dashboard.privy.io)
PRIVY_APP_ID=your-privy-app-id
PRIVY_APP_SECRET=your-privy-app-secret
PRIVY_VERIFICATION_KEY=your-verification-key

# JWT
JWT_SECRET=your-super-secret-jwt-key-change-this

# DFlow (Optional - for trading)
DFLOW_API_KEY=your-dflow-api-key
```

### 4. Seed Database

```bash
npm run db:seed
```

This will populate the database with initial crypto tokens.

### 5. Start Backend Server

```bash
# Development mode (with auto-reload)
npm run dev

# Production mode
npm run build
npm start
```

Server will run on `http://localhost:3000`

### 6. Test API

```bash
curl http://localhost:3000/health
```

Should return:
```json
{
  "status": "ok",
  "timestamp": "2025-10-24T...",
  "service": "IndexOne API"
}
```

---

## 🔐 Privy Setup

### 1. Create Privy Account

1. Go to https://dashboard.privy.io
2. Sign up for an account
3. Create a new app

### 2. Configure Privy App

1. **App Settings**:
   - Enable "Embedded Wallets"
   - Set login methods (Email, Social, etc.)
   - Configure wallet chain (Ethereum, Solana, etc.)

2. **Allowed Origins**:
   - Add `http://localhost:3000` for development
   - Add your production domain

3. **Get Credentials**:
   - Copy App ID
   - Copy App Secret
   - Copy Verification Key

### 3. Update Configuration

**Backend** (`backend/.env`):
```env
PRIVY_APP_ID=your-app-id
PRIVY_APP_SECRET=your-app-secret
PRIVY_VERIFICATION_KEY=your-verification-key
```

**Flutter** (`lib/services/privy_service.dart`):
```dart
static const String _privyAppId = 'your-app-id';
```

---

## 🔄 Authentication Flow

1. User opens IndexOne app
2. Taps "Sign In with Privy"
3. WebView opens with Privy login
4. User authenticates (email, social, etc.)
5. Privy creates embedded wallet automatically
6. App receives auth token
7. App sends token to backend `/api/auth/privy-login`
8. Backend verifies token with Privy
9. Backend creates/updates user in database
10. Backend returns user data
11. App stores token and navigates to home

---

## 📊 Database Schema

Key tables created by `schema.sql`:

- **users** - User accounts (linked to Privy ID)
- **tokens** - Whitelisted crypto tokens
- **indexes** - User-created indexes
- **index_allocations** - Private token allocations (NEVER exposed)
- **investments** - User investments
- **commissions** - Creator earnings
- **performance_history** - Index performance data

---

## 🚀 Testing the Complete Flow

### 1. Start Backend

```bash
cd backend
npm run dev
```

### 2. Run Flutter App

```bash
cd frontend
flutter run -d <your-android-device>
```

### 3. Test Authentication

1. App opens to welcome screen
2. Tap "Get Started"
3. Tap "Sign In with Privy"
4. Complete Privy authentication
5. Should navigate to home screen

### 4. Test Features

- **Browse Indexes**: View published indexes
- **Create Index**: Create custom index with allocations
- **Invest**: Invest in an index (mock data for now)
- **Portfolio**: View your investments
- **Dashboard**: View creator stats and earnings

---

## 🔧 Development Tips

### Hot Reload (Flutter)

Press `r` in terminal for hot reload after code changes.

### Backend Auto-Reload

Using `nodemon`, backend auto-reloads on file changes.

### View Logs

**Backend**:
```bash
# Logs are printed to console
npm run dev
```

**Flutter**:
```bash
# Logs in terminal where flutter run is running
flutter run
```

### Database Queries

**Supabase**:
- Use SQL Editor in Supabase dashboard

**Local PostgreSQL**:
```bash
psql indexone
SELECT * FROM users;
```

---

## 🐛 Troubleshooting

### Backend won't start

- Check DATABASE_URL is correct
- Ensure PostgreSQL is running
- Verify all env variables are set

### Privy login fails

- Check PRIVY_APP_ID matches in Flutter and backend
- Verify Privy credentials in .env
- Check allowed origins in Privy dashboard

### Flutter build errors

```bash
flutter clean
flutter pub get
flutter run
```

### Database connection errors

- Verify DATABASE_URL format
- Check PostgreSQL is running
- Test connection: `psql $DATABASE_URL`

---

## 📦 Project Structure

```
IndexOne/
├── frontend/                     # Flutter mobile app
│   ├── lib/                      # App source code
│   │   ├── screens/              # All screens
│   │   ├── services/             # API & Privy services
│   │   ├── models/               # Data models
│   │   └── widgets/              # Reusable components
│   ├── android/                  # Android configuration
│   ├── ios/                      # iOS configuration
│   └── assets/                   # Images & icons
├── backend/                      # Node.js API
│   ├── src/
│   │   ├── controllers/          # Route handlers
│   │   ├── routes/               # API routes
│   │   ├── middleware/           # Auth & error handling
│   │   └── db/                   # Database schema & seeds
│   └── package.json
├── README.md                     # Project overview
└── SETUP_GUIDE.md                # This file
```

---

## 🚧 TODO / Next Steps

### High Priority
- [ ] Configure Privy App ID in Flutter
- [ ] Set up Supabase/PostgreSQL database
- [ ] Configure Privy credentials in backend
- [ ] Test complete auth flow
- [ ] Update backend URL for production

### Medium Priority
- [ ] Integrate DFlow for on-chain trading
- [ ] Implement actual ROI calculations
- [ ] Add price update cron job (CoinGecko)
- [ ] Add comprehensive error handling
- [ ] Add request validation

### Low Priority
- [ ] Add rate limiting
- [ ] Add logging (Winston)
- [ ] Add tests (Jest + Flutter tests)
- [ ] Add API documentation (Swagger)
- [ ] Deploy to production

---

## 📞 Support

### Documentation
- **Flutter**: `README.md`, `QUICKSTART.md`
- **Backend**: `backend/README.md`
- **API**: `BACKEND_API.md`
- **Design**: `DESIGN_SPECS.md`

### External Resources
- Privy Docs: https://docs.privy.io
- Supabase Docs: https://supabase.com/docs
- Flutter Docs: https://flutter.dev/docs
- DFlow Docs: https://docs.dflow.net

---

## ✅ Ready to Deploy?

Before deploying to production:

1. ✅ Privy configured and tested
2. ✅ Database schema applied
3. ✅ Environment variables set
4. ✅ Backend running and accessible
5. ✅ Flutter app builds successfully
6. ✅ Authentication flow works end-to-end
7. ⬜ DFlow integration complete
8. ⬜ Error handling comprehensive
9. ⬜ Security audit complete
10. ⬜ Performance testing done

---

**Happy Building! 🚀**
