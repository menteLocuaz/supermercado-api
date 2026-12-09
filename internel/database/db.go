package database

import (
	"context"
	"database/sql"
	"fmt"
	"time"

	"github.com/jackc/pgx/v5/pgxpool"
	_ "github.com/jackc/pgx/v5/stdlib"
)

// OpenPool opens a pgx connection pool and verifies connectivity.
func OpenPool(ctx context.Context, cfg Config) (*pgxpool.Pool, error) {
	poolCfg, err := pgxpool.ParseConfig(cfg.DSN())
	if err != nil {
		return nil, fmt.Errorf("parse database config: %w", err)
	}

	poolCfg.MaxConns = 10
	poolCfg.MinConns = 1
	poolCfg.MaxConnLifetime = 30 * time.Minute
	poolCfg.MaxConnIdleTime = 5 * time.Minute

	pool, err := pgxpool.NewWithConfig(ctx, poolCfg)
	if err != nil {
		return nil, fmt.Errorf("open database pool: %w", err)
	}
	if err := pool.Ping(ctx); err != nil {
		pool.Close()
		return nil, fmt.Errorf("ping database: %w", err)
	}
	return pool, nil
}

// Connect is an alias for OpenPool.
func Connect(ctx context.Context, cfg Config) (*pgxpool.Pool, error) {
	return OpenPool(ctx, cfg)
}

// NewPool is an alias for OpenPool.
func NewPool(ctx context.Context, cfg Config) (*pgxpool.Pool, error) {
	return OpenPool(ctx, cfg)
}

// OpenDB opens a *sql.DB handle (useful for migrations and tooling).
func OpenDB(ctx context.Context, cfg Config) (*sql.DB, error) {
	db, err := sql.Open("pgx", cfg.DSN())
	if err != nil {
		return nil, fmt.Errorf("open database: %w", err)
	}
	db.SetMaxOpenConns(10)
	db.SetMaxIdleConns(2)
	db.SetConnMaxLifetime(30 * time.Minute)

	if err := db.PingContext(ctx); err != nil {
		db.Close()
		return nil, fmt.Errorf("ping database: %w", err)
	}
	return db, nil
}

// Open is an alias for OpenDB.
func Open(ctx context.Context, cfg Config) (*sql.DB, error) {
	return OpenDB(ctx, cfg)
}

// ConnectDB is an alias for OpenDB.
func ConnectDB(ctx context.Context, cfg Config) (*sql.DB, error) {
	return OpenDB(ctx, cfg)
}
