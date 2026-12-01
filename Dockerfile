FROM golang:1.22-alpine AS builder

WORKDIR /app
COPY go.mod go.sum ./
RUN go mod download
COPY . .
RUN CGO_ENABLED=0 GOOS=linux go build -trimpath -ldflags="-s -w" -o service .

FROM alpine:3.20
RUN apk --no-cache add ca-certificates && adduser -D -g '' appuser
WORKDIR /app
COPY --from=builder /app/service .
USER appuser
EXPOSE 8080
HEALTHCHECK --interval=5s --timeout=3s --retries=10 CMD wget -q -O /dev/null http://localhost:8080/health || exit 1
CMD ["./service"]
