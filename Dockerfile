# Copyright (C) 2026 Suleimanov Roman Muzafeddinovich and contributors
# SPDX-License-Identifier: LicenseRef-Prosperity-3.0.0

# GlassDrops server image — monolith-first (control plane + edge contracts
# in one binary). Zero-Persistence: no volumes, no data directories.
FROM golang:1.27-alpine@sha256:f92b6ef800e499660581efdabdf25d9d817a9d124eaf900924f0504e7e27e12d AS build
WORKDIR /src
COPY go.mod ./
# go.sum is absent while the module has zero external deps; the COPY above
# is adjusted when the first dependency lands.
COPY cmd/ cmd/
COPY internal/ internal/
RUN CGO_ENABLED=0 go build -ldflags '-s -w' -o /out/server ./cmd/server

# distroless nonroot: no shell, no package manager, runs as uid 65532.
# static-debian12 over scratch because CA certs are required once the
# server calls the Telegram Bot API (S4+).
FROM gcr.io/distroless/static-debian12:nonroot@sha256:afa5c872c891853ca7fcf1f12c3edb23f7eeef36189728842dd51042ff57f7ab
USER nonroot
COPY --from=build /out/server /usr/local/bin/server
EXPOSE 8081
ENTRYPOINT ["server"]
