package main

import (
	"MedExpert/internal/infrastructure/database"
	"MedExpert/internal/infrastructure/logging"
	"log"
	"os"
	"os/signal"
	"syscall"
)

func main() {
	logger, err := logging.New(true)

	if err != nil {
		log.Fatal("Failed to initialize logger:", err)
	}

	defer logger.Close()

	logger.Info("Starting server")

	dbPath := "./db/medexpert.db"
	sqliteDB, err := database.NewSqliteClient(dbPath, logger)

	if err != nil {
		logger.Fatalf("Failed to initialize database: %v", err)
	}

	defer sqliteDB.Close()

	quit := make(chan os.Signal, 1)
	signal.Notify(quit, syscall.SIGINT, syscall.SIGTERM)
	<-quit
	logger.Info("Shutting down server")
}
