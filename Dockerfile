FROM golang:1.27-alpine3.23 AS builder

WORKDIR /app

COPY go.mod go.sum ./
RUN go mod download

COPY . .

RUN go generate ./...
RUN CGO_ENABLED=0 go build -trimpath -ldflags="-s -w" -o /app/bot .

FROM alpine:3.23

RUN apk add --no-cache ca-certificates libstdc++ openssl
WORKDIR /app
COPY --from=builder /app/bot /app/bot
COPY --from=builder /app/libtdjson.so* /app/

CMD ["/app/bot"]
