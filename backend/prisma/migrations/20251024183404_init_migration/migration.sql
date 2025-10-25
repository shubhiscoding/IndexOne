-- CreateTable
CREATE TABLE "users" (
    "id" TEXT NOT NULL,
    "privy_id" TEXT NOT NULL,
    "wallet_address" TEXT NOT NULL,
    "email" TEXT,
    "name" TEXT,
    "total_invested" DECIMAL(20,2) NOT NULL DEFAULT 0,
    "portfolio_value" DECIMAL(20,2) NOT NULL DEFAULT 0,
    "total_commissions_earned" DECIMAL(20,2) NOT NULL DEFAULT 0,
    "created_at" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updated_at" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "users_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "indexes" (
    "id" TEXT NOT NULL,
    "name" TEXT NOT NULL,
    "creator_id" TEXT NOT NULL,
    "is_published" BOOLEAN NOT NULL DEFAULT false,
    "total_invested" DECIMAL(20,2) NOT NULL DEFAULT 0,
    "created_at" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updated_at" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "indexes_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "index_allocations" (
    "id" TEXT NOT NULL,
    "index_id" TEXT NOT NULL,
    "token_mint_address" TEXT NOT NULL,
    "percentage" DECIMAL(5,2) NOT NULL,
    "created_at" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "index_allocations_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "investments" (
    "id" TEXT NOT NULL,
    "user_id" TEXT NOT NULL,
    "index_id" TEXT NOT NULL,
    "amount" DECIMAL(20,2) NOT NULL,
    "transaction_hash" TEXT,
    "invested_at" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "investments_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "commissions" (
    "id" TEXT NOT NULL,
    "creator_id" TEXT NOT NULL,
    "investment_id" TEXT NOT NULL,
    "index_id" TEXT NOT NULL,
    "amount" DECIMAL(20,2) NOT NULL,
    "transaction_hash" TEXT,
    "paid_at" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "commissions_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "performance_history" (
    "id" TEXT NOT NULL,
    "index_id" TEXT NOT NULL,
    "date" DATE NOT NULL,
    "value" DECIMAL(20,2) NOT NULL,
    "created_at" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "performance_history_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "investment_tokens" (
    "id" TEXT NOT NULL,
    "investment_id" TEXT NOT NULL,
    "token_mint_address" TEXT NOT NULL,
    "amount" DECIMAL(20,8) NOT NULL,
    "purchase_price" DECIMAL(20,8) NOT NULL,
    "created_at" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "investment_tokens_pkey" PRIMARY KEY ("id")
);

-- CreateIndex
CREATE UNIQUE INDEX "users_privy_id_key" ON "users"("privy_id");

-- CreateIndex
CREATE UNIQUE INDEX "users_wallet_address_key" ON "users"("wallet_address");

-- CreateIndex
CREATE INDEX "indexes_creator_id_idx" ON "indexes"("creator_id");

-- CreateIndex
CREATE INDEX "indexes_is_published_idx" ON "indexes"("is_published");

-- CreateIndex
CREATE INDEX "index_allocations_index_id_idx" ON "index_allocations"("index_id");

-- CreateIndex
CREATE UNIQUE INDEX "index_allocations_index_id_token_mint_address_key" ON "index_allocations"("index_id", "token_mint_address");

-- CreateIndex
CREATE INDEX "investments_user_id_idx" ON "investments"("user_id");

-- CreateIndex
CREATE INDEX "investments_index_id_idx" ON "investments"("index_id");

-- CreateIndex
CREATE INDEX "investments_invested_at_idx" ON "investments"("invested_at");

-- CreateIndex
CREATE INDEX "commissions_creator_id_idx" ON "commissions"("creator_id");

-- CreateIndex
CREATE INDEX "commissions_paid_at_idx" ON "commissions"("paid_at");

-- CreateIndex
CREATE INDEX "performance_history_index_id_idx" ON "performance_history"("index_id");

-- CreateIndex
CREATE INDEX "performance_history_date_idx" ON "performance_history"("date");

-- CreateIndex
CREATE UNIQUE INDEX "performance_history_index_id_date_key" ON "performance_history"("index_id", "date");

-- CreateIndex
CREATE INDEX "investment_tokens_investment_id_idx" ON "investment_tokens"("investment_id");

-- AddForeignKey
ALTER TABLE "indexes" ADD CONSTRAINT "indexes_creator_id_fkey" FOREIGN KEY ("creator_id") REFERENCES "users"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "index_allocations" ADD CONSTRAINT "index_allocations_index_id_fkey" FOREIGN KEY ("index_id") REFERENCES "indexes"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "investments" ADD CONSTRAINT "investments_user_id_fkey" FOREIGN KEY ("user_id") REFERENCES "users"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "investments" ADD CONSTRAINT "investments_index_id_fkey" FOREIGN KEY ("index_id") REFERENCES "indexes"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "commissions" ADD CONSTRAINT "commissions_creator_id_fkey" FOREIGN KEY ("creator_id") REFERENCES "users"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "commissions" ADD CONSTRAINT "commissions_investment_id_fkey" FOREIGN KEY ("investment_id") REFERENCES "investments"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "commissions" ADD CONSTRAINT "commissions_index_id_fkey" FOREIGN KEY ("index_id") REFERENCES "indexes"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "performance_history" ADD CONSTRAINT "performance_history_index_id_fkey" FOREIGN KEY ("index_id") REFERENCES "indexes"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "investment_tokens" ADD CONSTRAINT "investment_tokens_investment_id_fkey" FOREIGN KEY ("investment_id") REFERENCES "investments"("id") ON DELETE CASCADE ON UPDATE CASCADE;
