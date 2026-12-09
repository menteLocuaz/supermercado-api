package database

import (
	"context"
	"database/sql"
	"errors"
	"fmt"
	"io/fs"

	"github.com/golang-migrate/migrate/v4"
	"github.com/golang-migrate/migrate/v4/database/pgx"
	_ "github.com/golang-migrate/migrate/v4/source/file"
	"github.com/golang-migrate/migrate/v4/source/iofs"
)

// MigrateUp applies all pending "up" migrations from migrationsPath.
// If a migration fails, it attempts to roll back (down) before returning
// the original error.
func MigrateUp(ctx context.Context, cfg Config, migrationsPath string) error {
	db, err := OpenDB(ctx, cfg)
	if err != nil {
		return err
	}
	defer db.Close()

	driver, err := pgx.WithInstance(db, &pgx.Config{})
	if err != nil {
		return fmt.Errorf("create migration driver: %w", err)
	}

	m, err := migrate.NewWithDatabaseInstance("file://"+migrationsPath, cfg.DBName, driver)
	if err != nil {
		return fmt.Errorf("create migrator: %w", err)
	}
	defer m.Close()

	if err := m.Up(); err != nil && !errors.Is(err, migrate.ErrNoChange) {
		// Clear the "dirty" flag left by the failed migration so that the
		// rollback below can actually run.
		if v, dirty, verr := m.Version(); verr == nil && dirty {
			_ = m.Force(int(v) - 1)
		}
		// Best-effort rollback so the database is not left half-migrated.
		if downErr := m.Down(); downErr != nil && !errors.Is(downErr, migrate.ErrNoChange) {
			return fmt.Errorf("migrate up failed: %w (rollback also failed: %v)", err, downErr)
		}
		return fmt.Errorf("migrate up failed, rolled back: %w", err)
	}
	return nil
}

// RunMigrations is an alias for MigrateUp.
func RunMigrations(ctx context.Context, cfg Config, migrationsPath string) error {
	return MigrateUp(ctx, cfg, migrationsPath)
}

// Migrate is an alias for MigrateUp.
func Migrate(ctx context.Context, cfg Config, migrationsPath string) error {
	return MigrateUp(ctx, cfg, migrationsPath)
}

// MigrateDown rolls back all applied migrations.
func MigrateDown(ctx context.Context, cfg Config, migrationsPath string) error {
	db, err := OpenDB(ctx, cfg)
	if err != nil {
		return err
	}
	defer db.Close()

	driver, err := pgx.WithInstance(db, &pgx.Config{})
	if err != nil {
		return fmt.Errorf("create migration driver: %w", err)
	}

	m, err := migrate.NewWithDatabaseInstance("file://"+migrationsPath, cfg.DBName, driver)
	if err != nil {
		return fmt.Errorf("create migrator: %w", err)
	}
	defer m.Close()

	if err := m.Down(); err != nil && !errors.Is(err, migrate.ErrNoChange) {
		return fmt.Errorf("migrate down: %w", err)
	}
	return nil
}

// Rollback is an alias for MigrateDown.
func Rollback(ctx context.Context, cfg Config, migrationsPath string) error {
	return MigrateDown(ctx, cfg, migrationsPath)
}

// MigrateUpFS applies pending "up" migrations from an io/fs filesystem
// (for example an embed.FS). root is the directory inside fsys that holds
// the migration files.
func MigrateUpFS(ctx context.Context, cfg Config, fsys fs.FS, root string) error {
	db, err := OpenDB(ctx, cfg)
	if err != nil {
		return err
	}
	defer db.Close()

	driver, err := pgx.WithInstance(db, &pgx.Config{})
	if err != nil {
		return fmt.Errorf("create migration driver: %w", err)
	}

	src, err := iofs.New(fsys, root)
	if err != nil {
		return fmt.Errorf("create migration source: %w", err)
	}

	m, err := migrate.NewWithInstance("iofs", src, cfg.DBName, driver)
	if err != nil {
		return fmt.Errorf("create migrator: %w", err)
	}
	defer m.Close()

	if err := m.Up(); err != nil && !errors.Is(err, migrate.ErrNoChange) {
		if v, dirty, verr := m.Version(); verr == nil && dirty {
			_ = m.Force(int(v) - 1)
		}
		if downErr := m.Down(); downErr != nil && !errors.Is(downErr, migrate.ErrNoChange) {
			return fmt.Errorf("migrate up failed: %w (rollback also failed: %v)", err, downErr)
		}
		return fmt.Errorf("migrate up failed, rolled back: %w", err)
	}
	return nil
}

// MigrateDownFS rolls back all applied migrations from an io/fs filesystem.
func MigrateDownFS(ctx context.Context, cfg Config, fsys fs.FS, root string) error {
	db, err := OpenDB(ctx, cfg)
	if err != nil {
		return err
	}
	defer db.Close()

	driver, err := pgx.WithInstance(db, &pgx.Config{})
	if err != nil {
		return fmt.Errorf("create migration driver: %w", err)
	}

	src, err := iofs.New(fsys, root)
	if err != nil {
		return fmt.Errorf("create migration source: %w", err)
	}

	m, err := migrate.NewWithInstance("iofs", src, cfg.DBName, driver)
	if err != nil {
		return fmt.Errorf("create migrator: %w", err)
	}
	defer m.Close()

	if err := m.Down(); err != nil && !errors.Is(err, migrate.ErrNoChange) {
		return fmt.Errorf("migrate down: %w", err)
	}
	return nil
}

// MigrateTx runs migrations inside a transaction? golang-migrate manages its own.
// Kept for compatibility with callers expecting a sql.DB.
func MigrateWithDB(ctx context.Context, db *sql.DB, migrationsPath string, cfg Config) error {
	driver, err := pgx.WithInstance(db, &pgx.Config{})
	if err != nil {
		return fmt.Errorf("create migration driver: %w", err)
	}
	m, err := migrate.NewWithDatabaseInstance("file://"+migrationsPath, cfg.DBName, driver)
	if err != nil {
		return fmt.Errorf("create migrator: %w", err)
	}
	defer m.Close()
	if err := m.Up(); err != nil && !errors.Is(err, migrate.ErrNoChange) {
		if v, dirty, verr := m.Version(); verr == nil && dirty {
			_ = m.Force(int(v) - 1)
		}
		_ = m.Down()
		return fmt.Errorf("migrate up failed, rolled back: %w", err)
	}
	return nil
}
