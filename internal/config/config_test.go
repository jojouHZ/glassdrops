// Copyright (C) 2026 Suleimanov Roman Muzafeddinovich and contributors
// SPDX-License-Identifier: LicenseRef-Prosperity-3.0.0

package config

import "testing"

func TestLoadDefault(t *testing.T) {
	cfg, err := Load()
	if err != nil {
		t.Fatalf("Load: %v", err)
	}
	if cfg.ListenAddr != ":8081" {
		t.Fatalf("ListenAddr = %q, want :8081", cfg.ListenAddr)
	}
}

func TestLoadOverride(t *testing.T) {
	t.Setenv("RISTREL_DROP_LISTEN", "127.0.0.1:9090")
	cfg, err := Load()
	if err != nil {
		t.Fatalf("Load: %v", err)
	}
	if cfg.ListenAddr != "127.0.0.1:9090" {
		t.Fatalf("ListenAddr = %q, want 127.0.0.1:9090", cfg.ListenAddr)
	}
}

func TestLoadRejectsGarbage(t *testing.T) {
	t.Setenv("RISTREL_DROP_LISTEN", "not-a-host-port-pair!!!")
	if _, err := Load(); err == nil {
		t.Fatal("Load: expected error for malformed RISTREL_DROP_LISTEN, got nil")
	}
}

func TestLoadRejectsBadPort(t *testing.T) {
	for _, v := range []string{":abc", ":99999", "localhost:", ":0"} {
		t.Setenv("RISTREL_DROP_LISTEN", v)
		if _, err := Load(); err == nil {
			t.Errorf("Load(%q): expected error, got nil", v)
		}
	}
}
