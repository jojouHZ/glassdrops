// Copyright (C) 2026 Suleimanov Roman Muzafeddinovich and contributors
// SPDX-License-Identifier: LicenseRef-Prosperity-3.0.0

// Package config loads process configuration from environment variables.
package config

import (
	"fmt"
	"net"
	"os"
)

const defaultListenAddr = ":8081"

// Config holds the server process configuration.
type Config struct {
	// ListenAddr is the host:port the HTTP server binds to.
	ListenAddr string
}

// Load reads configuration from the environment. GLASSDROPS_LISTEN
// overrides the listen address (default :8081); the value must parse
// as host:port or loading fails fast.
func Load() (Config, error) {
	cfg := Config{ListenAddr: defaultListenAddr}
	if v := os.Getenv("GLASSDROPS_LISTEN"); v != "" {
		if _, _, err := net.SplitHostPort(v); err != nil {
			return Config{}, fmt.Errorf("GLASSDROPS_LISTEN %q is not a valid host:port: %w", v, err)
		}
		cfg.ListenAddr = v
	}
	return cfg, nil
}
