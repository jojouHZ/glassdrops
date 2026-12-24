// Copyright (C) 2026 GlassDrops contributors
// SPDX-License-Identifier: AGPL-3.0-only

import { mount } from "@vue/test-utils";
import { describe, expect, it } from "vitest";
import App from "./App.vue";

describe("TMA shell", () => {
  it("mounts and renders the placeholder screen", () => {
    const wrapper = mount(App);
    expect(wrapper.text()).toContain("GlassDrops");
    expect(wrapper.text()).toContain("Drop zone");
  });
});
