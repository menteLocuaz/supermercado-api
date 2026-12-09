package database

import (
	"fmt"
	"os"
	"strconv"
)

// Config holds the connection parameters for PostgreSQL.
type Config struct {
	Host     string
	Port     int
	User     string
	Password string
	DBName   string
	SSLMode  string

	// URL, when set, takes precedence over the individual fields above.
	URL string
}

// DefaultConfig returns the defaults used by the project (see docker-compose.yml).
func DefaultConfig() Config {
	return Config{
		Host:     "localhost",
		Port:     5432,
		User:     "admin",
		Password: "psy1234",
		DBName:   "snorlax",
		SSLMode:  "disable",
	}
}

// ConfigFromEnv loads a Config from environment variables, falling back to
// DefaultConfig for anything that is not set.
func ConfigFromEnv() Config {
	cfg := DefaultConfig()

	if v := os.Getenv("DB_HOST"); v != "" {
		cfg.Host = v
	}
	if v := os.Getenv("DB_PORT"); v != "" {
		if n, err := strconv.Atoi(v); err == nil {
			cfg.Port = n
		}
	}
	if v := os.Getenv("DB_USER"); v != "" {
		cfg.User = v
	}
	if v := os.Getenv("DB_PASSWORD"); v != "" {
		cfg.Password = v
	}
	if v := os.Getenv("DB_NAME"); v != "" {
		cfg.DBName = v
	}
	if v := os.Getenv("DB_SSLMODE"); v != "" {
		cfg.SSLMode = v
	}
	if v := os.Getenv("DATABASE_URL"); v != "" {
		cfg.URL = v
	}

	return cfg
}

// LoadConfig is an alias for ConfigFromEnv.
func LoadConfig() Config { return ConfigFromEnv() }

// DSN returns a PostgreSQL connection string.
func (c Config) DSN() string {
	if c.URL != "" {
		return c.URL
	}
	return fmt.Sprintf("postgres://%s:%s@%s:%d/%s?sslmode=%s",
		c.User, c.Password, c.Host, c.Port, c.DBName, c.SSLMode)
}
