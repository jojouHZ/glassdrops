// Copyright (C) 2026 GlassDrops contributors
// SPDX-License-Identifier: AGPL-3.0-only

import { createPinia } from "pinia";
import { createApp } from "vue";
import App from "./App.vue";

// Telegram WebApp wiring (telegram-web-app.js, initData pass-through,
// theme integration) lands in S5 — the S1 shell must stay Telegram-free
// so no partial initData handling can exist before HMAC validation (S4).
createApp(App).use(createPinia()).mount("#app");
