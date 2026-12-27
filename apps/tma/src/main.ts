// Copyright (C) 2026 Suleimanov Roman Muzafeddinovich and contributors
// SPDX-License-Identifier: LicenseRef-Prosperity-3.0.0

import { createPinia } from "pinia";
import { createApp } from "vue";
import App from "./App.vue";

// Telegram WebApp wiring is not added yet: initData must not be handled
// before the server can verify it.
createApp(App).use(createPinia()).mount("#app");
