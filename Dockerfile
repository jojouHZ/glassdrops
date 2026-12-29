# Copyright (C) 2026 Suleimanov Roman Muzafeddinovich and contributors
# SPDX-License-Identifier: LicenseRef-Prosperity-3.0.0

# Ristrel Drop server image. No volumes: nothing is stored.
FROM golang:1.27-alpine@sha256:8a75a689dd0c842764e6df05ff6d8a06fd2c2824f3668352f747bef28e6b39fa AS build
WORKDIR /src
COPY go.mod ./
# go.sum is absent while the module has zero external deps; the COPY above
# is adjusted when the first dependency lands.
COPY cmd/ cmd/
COPY internal/ internal/
RUN CGO_ENABLED=0 go build -ldflags '-s -w' -o /out/server ./cmd/server

# distroless nonroot: no shell, no package manager, runs as uid 65532.
# static-debian12 over scratch because CA certs are required once the
# server calls the Telegram Bot API.
FROM gcr.io/distroless/static-debian12:nonroot@sha256:afa5c872c891853ca7fcf1f12c3edb23f7eeef36189728842dd51042ff57f7ab
USER nonroot
COPY --from=build /out/server /usr/local/bin/server
EXPOSE 8081
ENTRYPOINT ["server"]
