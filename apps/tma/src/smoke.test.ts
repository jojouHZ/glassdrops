// Copyright (C) 2026 Suleimanov Roman Muzafeddinovich and contributors
// SPDX-License-Identifier: LicenseRef-Prosperity-3.0.0

import { mount } from "@vue/test-utils";
import { describe, expect, it } from "vitest";
import App from "./App.vue";

describe("TMA shell", () => {
  it("mounts and renders the placeholder screen", () => {
    const wrapper = mount(App);
    expect(wrapper.text()).toContain("Ristrel Drop");
    expect(wrapper.text()).toContain("Drop zone");
  });
});
