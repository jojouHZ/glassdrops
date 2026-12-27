// Copyright (C) 2026 Suleimanov Roman Muzafeddinovich and contributors
// SPDX-License-Identifier: LicenseRef-Prosperity-3.0.0

package main

import (
	"net/http"
	"net/http/httptest"
	"strings"
	"testing"
)

// Assigning to version also guards the release build: -ldflags -X silently
// does nothing for constants.
func TestHealthzReportsInjectedVersion(t *testing.T) {
	version = "1.2.3"
	rec := httptest.NewRecorder()
	newMux().ServeHTTP(rec, httptest.NewRequest(http.MethodGet, "/healthz", nil))
	if rec.Code != http.StatusOK || !strings.Contains(rec.Body.String(), `"version":"1.2.3"`) {
		t.Fatalf("healthz = %d %s", rec.Code, rec.Body.String())
	}
}
