# IndexOne - Crypto Index Investment Platform

(A Demo repo for hackathon purpose) A minimalist, user-friendly mobile app for creating and investing in crypto indexes.

## Overview

IndexOne allows users to:
- Browse and invest in published crypto indexes
- Create custom indexes with selected tokens and allocations
- Earn commissions from published indexes
- Track portfolio performance and ROI

## Tech Stack

### Frontend
- **Flutter** - Cross-platform mobile development (iOS + Android)
- **Provider** - State management
- **Go Router** - Navigation

## Project Structure

```
IndexOne/
├── frontend/              # Flutter mobile app (iOS & Android)
│   ├── lib/              # App source code
│   ├── android/          # Android configuration
│   ├── ios/              # iOS configuration
│   └── assets/           # Images & icons
├── backend/              # Node.js + TypeScript API
│   └── src/
│       ├── controllers/  # Route handlers
│       ├── routes/       # API endpoints
│       ├── middleware/   # Privy auth & error handling
│       └── db/           # Database schema & seeds
├── README.md             # This file
└── SETUP_GUIDE.md        # Complete setup instructions
```

## Quick Start

### Prerequisites
- Flutter SDK 3.0+
- Node.js 18+
- PostgreSQL or Supabase
- Privy account (https://dashboard.privy.io)

### 1. Install Dependencies

```bash
# Frontend
cd frontend
flutter pub get

# Backend
cd ../backend
npm install
```

### 2. Configure Privy

1. Create app at https://dashboard.privy.io
2. Update `backend/.env` with Privy credentials
3. Update `frontend/lib/services/privy_service.dart` with App ID

### 3. Setup Database

```bash
cd backend
# Run schema (Supabase SQL editor or local psql)
psql your_database < src/db/schema.sql

# Seed tokens
npm run db:seed
```

### 4. Run

```bash
# Terminal 1: Backend
cd backend
npm run dev

# Terminal 2: Flutter
cd frontend
flutter run -d <your-android-device>
```

## Documentation

- **SETUP_GUIDE.md** - Complete setup and configuration guide
- **backend/README.md** - Backend API documentation

## Tech Stack

**Frontend:**
- Flutter 3.0+ (iOS & Android)
- Privy SDK for authentication
- Go Router, FL Chart, Provider

**Backend:**
- Node.js + TypeScript
- Express.js REST API
- PostgreSQL / Supabase
- Privy authentication
- DFlow integration (TODO)

## Authentication Flow

1. User taps "Sign In with Privy"
2. Privy handles authentication (email/social)
3. Embedded wallet created automatically
4. App receives auth token
5. Backend verifies token and creates user
6. User navigates to home screen

## Design Philosophy

- **No Crypto Jargon**: Uses "Invest", "Portfolio", "Commission"
- **Minimalist UI**: Clean fintech-inspired design
- **Privacy-First**: Allocations remain private
- **Frictionless**: Auto wallets, no signatures

## Features

✅ Privy authentication with embedded wallets  
✅ Browse and search published indexes  
✅ View performance charts and details  
✅ Invest in indexes  
✅ Create custom indexes (2-10 tokens)  
✅ Private allocation percentages  
✅ Publish/unpublish indexes  
✅ Earn 1% commissions  
✅ Portfolio tracking  
✅ Creator dashboard  

## Security

- Privy token verification
- Private allocations never exposed
- Secure token storage (flutter_secure_storage)
- SQL injection prevention
- User ownership validation
- Push notifications for performance updates

## License

Proprietary - All rights reserved
