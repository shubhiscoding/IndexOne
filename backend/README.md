# IndexOne Backend API

Node.js + TypeScript backend for IndexOne crypto index investment platform.

## Features

- ✅ Privy authentication (embedded wallets)
- ✅ PostgreSQL database with Supabase
- ✅ RESTful API endpoints
- ✅ JWT token verification
- ✅ Private allocation storage
- ✅ Commission tracking
- 🚧 DFlow integration (TODO)

## Setup

### 1. Install Dependencies

```bash
cd backend
npm install
```

### 2. Configure Environment

Copy `.env.example` to `.env` and fill in your credentials:

```bash
cp .env.example .env
```

Required environment variables:
- `DATABASE_URL` - PostgreSQL connection string
- `PRIVY_APP_ID` - Your Privy app ID
- `PRIVY_APP_SECRET` - Your Privy app secret

### 3. Setup Database

Generate Prisma Client and run migrations:

```bash
npm run prisma:generate
npm run prisma:migrate
```

This will create all tables in your database based on the Prisma schema.

### 5. Start Development Server

```bash
npm run dev
```

The API will be available at `http://localhost:3000`

## API Endpoints

### Authentication (Privy)

- `POST /api/auth/privy-login` - Login with Privy token
- `POST /api/auth/logout` - Logout
- `GET /api/auth/verify` - Verify auth token

### Indexes

- `GET /api/indexes` - Get all published indexes
- `GET /api/indexes/:id` - Get index details
- `POST /api/indexes` - Create new index (auth required)
- `PUT /api/indexes/:id` - Update index (auth required)
- `POST /api/indexes/:id/publish` - Publish/unpublish (auth required)
- `GET /api/indexes/my/all` - Get user's indexes (auth required)

### Investments

- `POST /api/investments` - Invest in index (auth required)
- `GET /api/investments/user` - Get user investments (auth required)
- `GET /api/investments/:id` - Get investment details (auth required)

### Dashboard

- `GET /api/dashboard/creator` - Get creator stats (auth required)

### Tokens

- `GET /api/tokens` - Get all active tokens
- `GET /api/tokens/:id` - Get token details

### User

- `GET /api/user/me` - Get current user (auth required)
- `PUT /api/user/me` - Update user (auth required)

## Authentication Flow

1. User authenticates with Privy in Flutter app
2. Flutter app receives Privy auth token
3. Flutter app sends token to `/api/auth/privy-login`
4. Backend verifies token with Privy
5. Backend creates/updates user in database
6. Backend returns user data
7. Flutter app stores token for subsequent requests

All protected endpoints require:
```
Authorization: Bearer <privy-auth-token>
```

## Database Schema

See `prisma/schema.prisma` for complete schema.

Key tables:
- `users` - User accounts (linked to Privy)
- `indexes` - User-created indexes
- `index_allocations` - Private token allocations with mint addresses (NEVER exposed publicly)
- `investments` - User investments
- `commissions` - Creator earnings
- `performance_history` - Index performance data
- `investment_tokens` - Token holdings per investment

**Note:** Token data is fetched dynamically from Jupiter API, not stored in database.

## Development

### Run in Development Mode

```bash
npm run dev
```

Uses `nodemon` for auto-reload on file changes.

### Build for Production

```bash
npm run build
npm start
```

### Project Structure

```
backend/
├── src/
│   ├── index.ts              # App entry point
│   ├── config/
│   │   └── database.ts       # Database connection
│   ├── controllers/          # Route controllers
│   ├── middleware/           # Auth, error handling
│   ├── routes/               # API routes
│   └── db/
│       ├── schema.sql        # Database schema
│       └── seed.ts           # Seed data
├── package.json
├── tsconfig.json
└── .env.example
```

## Security

- ✅ Privy token verification
- ✅ Private allocations never exposed
- ✅ User ownership validation
- ✅ SQL injection prevention (parameterized queries)
- ✅ CORS configuration
- ✅ Environment variable protection

## TODO

- [ ] Integrate DFlow for on-chain trading
- [ ] Implement actual ROI calculations
- [ ] Add price update cron job (CoinGecko API)
- [ ] Add rate limiting
- [ ] Add request validation
- [ ] Add comprehensive error handling
- [ ] Add logging (Winston/Pino)
- [ ] Add tests (Jest)
- [ ] Add API documentation (Swagger)

## License

Proprietary
