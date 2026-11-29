package medication

import (
	"errors"
	"time"
)

type DrugProduct struct {
	id                int64
	tradeNameID       int64
	dosageFormID      int64
	strengthValue     *float64
	strengthUnit      *string
	strengthPerVolume *string
	packSize          *float64
	packUnit          *string
	minAgeMonths      *int
	maxAgeYears       *int
	notes             *string
	createdAt         time.Time
	updatedAt         time.Time
}

var (
	ErrInvalidID            = errors.New("id is invalid")
	ErrIDAlreadInstalled    = errors.New("is is already installed")
	ErrTradeNameIDRequired  = errors.New("trade_name_id is required")
	ErrDosageFormIDRequired = errors.New("dosage_form_id is required")
)

func NewDrugProduct(
	tradeNameID, dosageFormID int64, strengthValue *float64, strengthUnit,
	strengthPerVolume *string, packSize *float64, packUnit *string,
	minAgeMonths, maxAgeYears *int, notes *string,
) (*DrugProduct, error) {

	if tradeNameID <= 0 {
		return nil, ErrTradeNameIDRequired
	}

	if dosageFormID <= 0 {
		return nil, ErrDosageFormIDRequired
	}

	return &DrugProduct{
		tradeNameID:       tradeNameID,
		dosageFormID:      dosageFormID,
		strengthValue:     strengthValue,
		strengthUnit:      strengthUnit,
		strengthPerVolume: strengthPerVolume,
		packSize:          packSize,
		packUnit:          packUnit,
		minAgeMonths:      minAgeMonths,
		maxAgeYears:       maxAgeYears,
		notes:             notes,
		createdAt:         time.Now(),
		updatedAt:         time.Now(),
	}, nil
}

func (d *DrugProduct) Update(tradeNameID, dosageFormID int64, strengthValue *float64, strengthUnit, strengthPerVolume *string, packSize *float64, packUnit *string, minAgeMonths, maxAgeYears *int, notes *string) error {

	if tradeNameID <= 0 {
		return ErrTradeNameIDRequired
	}

	if dosageFormID <= 0 {
		return ErrDosageFormIDRequired
	}
	d.tradeNameID = tradeNameID
	d.dosageFormID = dosageFormID
	d.strengthValue = strengthValue
	d.strengthUnit = strengthUnit
	d.strengthPerVolume = strengthPerVolume
	d.packSize = packSize
	d.packUnit = packUnit
	d.minAgeMonths = minAgeMonths
	d.maxAgeYears = maxAgeYears
	d.notes = notes
	return nil
}

func (d *DrugProduct) IsNew() bool { return d.id == 0 }

func (d *DrugProduct) SetID(id int64) error {
	if id <= 0 {
		return ErrInvalidID
	}

	if d.id == id {
		return ErrIDAlreadInstalled
	}

	d.id = id
	return nil
}

// Getters
func (d *DrugProduct) ID() int64                  { return d.id }
func (d *DrugProduct) TradeNameID() int64         { return d.tradeNameID }
func (d *DrugProduct) DosageFormID() int64        { return d.dosageFormID }
func (d *DrugProduct) StrengthValue() *float64    { return d.strengthValue }
func (d *DrugProduct) StrengthUnit() *string      { return d.strengthUnit }
func (d *DrugProduct) StrengthPerVolume() *string { return d.strengthPerVolume }
func (d *DrugProduct) PackSize() *float64         { return d.packSize }
func (d *DrugProduct) PackUnit() *string          { return d.packUnit }
func (d *DrugProduct) MinAgeMonths() *int         { return d.minAgeMonths }
func (d *DrugProduct) MaxAgeYears() *int          { return d.maxAgeYears }
func (d *DrugProduct) Notes() *string             { return d.notes }
func (d *DrugProduct) CreatedAt() time.Time       { return d.createdAt }
func (d *DrugProduct) UpdatedAt() time.Time       { return d.updatedAt }
