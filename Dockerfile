FROM golang:1.26-bookworm AS builder

WORKDIR /app

COPY go.mod go.sum ./
RUN go mod download

COPY . .

RUN CGP_ENABLED=0 GOOS=linux go build -o /MedExpert ./cmd/app/main.go

FROM debian:12-slim

WORKDIR /

COPY --from=builder /MedExpert /MedExpert

EXPOSE 8080

CMD ["/MedExpert"]