// Copyright (C) 2026 Suleimanov Roman Muzafeddinovich and contributors
// SPDX-License-Identifier: LicenseRef-Prosperity-3.0.0

// Package config loads process configuration from environment variables.
package config

import (
	"fmt"
	"net"
	"os"
	"strconv"
)

const defaultListenAddr = ":8081"

// Config holds the server process configuration.
type Config struct {
	// ListenAddr is the host:port the HTTP server binds to.
	ListenAddr string
}

// Load reads configuration from the environment. RISTREL_DROP_LISTEN
// overrides the listen address (default :8081); the value must be
// host:port with a numeric port in 1-65535 or loading fails fast.
func Load() (Config, error) {
	cfg := Config{ListenAddr: defaultListenAddr}
	if v := os.Getenv("RISTREL_DROP_LISTEN"); v != "" {
		if err := checkAddr(v); err != nil {
			return Config{}, fmt.Errorf("RISTREL_DROP_LISTEN %q is not a valid host:port: %w", v, err)
		}
		cfg.ListenAddr = v
	}
	return cfg, nil
}

func checkAddr(addr string) error {
	_, port, err := net.SplitHostPort(addr)
	if err != nil {
		return err
	}
	if n, err := strconv.ParseUint(port, 10, 16); err != nil || n == 0 {
		return fmt.Errorf("port %q is not in 1-65535", port)
	}
	return nil
}
