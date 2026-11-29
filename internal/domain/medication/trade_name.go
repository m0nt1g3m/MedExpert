package medication

import (
	"errors"
	"fmt"
	"regexp"
	"strings"
	"time"
	"unicode"
)

type TradeName struct {
	id        int64
	name      string
	nameLatin *string
	createdAt time.Time
	updatedAt time.Time
}

var (
	ErrTradeNameEmpty        = errors.New("trade name cannot be empty")
	ErrTradeNameTooLong      = errors.New("trade name longer than 255 characters")
	ErrTradeNameOnlyDigits   = errors.New("trade name cannot consist solely of numbers and symbols.")
	ErrTradeNameLatinInvalid = errors.New("latin name contains invalid characters")
	ErrTradeNameLatinTooLong = errors.New("latin name longer than 255 characters")
	ErrInvalidID             = errors.New("invalid ID")
	ErrIDAlreadySet          = errors.New("id is already set")
)

var latinNameRegex = regexp.MustCompile(`^[A-Za-z\s\-\.]+$`)

func NewTradeName(name string, nameLatin *string) (*TradeName, error) {
	name = strings.TrimSpace(name)

	if err := validateTradeName(name); err != nil {
		return nil, err
	}

	if err := validateLatinName(nameLatin); err != nil {
		return nil, err
	}

	now := time.Now()

	return &TradeName{
		name:      name,
		nameLatin: nameLatin,
		createdAt: now,
		updatedAt: now,
	}, nil
}

func validateTradeName(name string) error {
	if name == "" {
		return ErrTradeNameEmpty
	}

	if len([]rune(name)) > 255 {
		return ErrTradeNameTooLong
	}

	hasLetter := false

	for _, r := range name {
		if unicode.IsLetter(r) {
			hasLetter = true
		}
	}

	if !hasLetter {
		return ErrTradeNameOnlyDigits
	}
	return nil
}

func validateLatinName(name *string) error {
	if name == nil {
		return nil
	}

	trimmed := strings.TrimSpace(*name)

	if trimmed == "" {
		return nil
	}

	if len([]rune(trimmed)) > 255 {
		return ErrTradeNameLatinTooLong
	}

	if !latinNameRegex.MatchString(trimmed) {
		return fmt.Errorf("%w: %q", ErrTradeNameLatinInvalid, trimmed)
	}

	*name = trimmed
	return nil
}

func (t *TradeName) SetName(name string) error {
	if err := validateTradeName(name); err != nil {
		return err
	}

	t.name = name
	t.updatedAt = time.Now()
	return nil
}

func (t *TradeName) SetLatinName(nameLatin *string) error {
	if err := validateLatinName(nameLatin); err != nil {
		return err
	}

	t.nameLatin = nameLatin
	t.updatedAt = time.Now()
	return nil
}

// Getters
func (t *TradeName) ID() int64            { return t.id }
func (t *TradeName) Name() string         { return t.name }
func (t *TradeName) NameLatin() *string   { return t.nameLatin }
func (t *TradeName) CreatedAt() time.Time { return t.createdAt }
func (t *TradeName) UpdatedAt() time.Time { return t.updatedAt }
