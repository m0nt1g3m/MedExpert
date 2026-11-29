package database

import (
	"MedExpert/internal/infrastructure/logging"
	"context"
	"database/sql"
	"fmt"
	"os"
	"path/filepath"
	"time"

	_ "modernc.org/sqlite"
)

type Sqlite struct {
	db     *sql.DB
	logger *logging.Logger
}

func NewSqliteClient(dbPath string, logger *logging.Logger) (*Sqlite, error) {
	logger.Infof("Connecting to SQLite database at %s", dbPath)
	dbDir := filepath.Dir(dbPath)

	if err := os.MkdirAll(dbDir, 0755); err != nil {
		logger.Errorf("Failed to create database directory %s: %v", dbDir, err)
		return nil, fmt.Errorf("failed to create database directory %s: %w", dbDir, err)
	}

	db, err := sql.Open("sqlite", dbPath)
	if err != nil {
		logger.Errorf("Failed to open database: %v", err)
		return nil, fmt.Errorf("failed to open database: %w", err)
	}

	db.SetMaxOpenConns(1)
	db.SetMaxIdleConns(1)
	db.SetConnMaxLifetime(time.Hour)

	ctx, cancel := context.WithTimeout(context.Background(), 5*time.Second)
	defer cancel()

	if _, err := db.ExecContext(ctx, "PRAGMA foreign_keys = ON;"); err != nil {
		_ = db.Close()
		logger.Errorf("Failed to enable foreign keys: %v", err)
		return nil, fmt.Errorf("failed to enable foreign keys: %w", err)
	}

	logger.Debug("PRAGMA foreign_keys = ON applied")

	if _, err := db.ExecContext(ctx, "PRAGMA journal_mode = WAL;"); err != nil {
		_ = db.Close()
		logger.Errorf("Failed to set WAL mode: %v", err)
		return nil, fmt.Errorf("failed to set WAL mode: %w", err)
	}

	logger.Debug("PRAGMA journal_mode = WAL applied")

	if err := db.PingContext(ctx); err != nil {
		_ = db.Close()
		logger.Errorf("Failed to ping database: %v", err)
		return nil, fmt.Errorf("failed to ping database: %w", err)
	}

	logger.Info("SQLite database successfully connected")

	return &Sqlite{
		db:     db,
		logger: logger,
	}, nil
}

func (s *Sqlite) DB() *sql.DB {
	return s.db
}

func (s *Sqlite) Close() error {
	s.logger.Info("Closing SQLite database connection")

	if err := s.db.Close(); err != nil {
		s.logger.Errorf("Error closing database: %v", err)
		return err
	}

	s.logger.Info("Database connection closed successfully")
	return nil
}
