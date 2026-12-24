<!-- Copyright (C) 2026 Suleimanov Roman Muzafeddinovich and contributors -->
<!-- SPDX-License-Identifier: LicenseRef-Prosperity-3.0.0 -->
<script setup lang="ts">
const version = "dev";
</script>

<template>
  <main class="shell">
    <h1>GlassDrops</h1>
    <p class="tagline">E2EE file drops inside Telegram — zero persistence.</p>
    <p class="placeholder">Drop zone — coming in S5</p>
    <footer>v{{ version }} · Powered by OpenGlass E2EE</footer>
  </main>
</template>

<style scoped>
.shell {
  min-height: 100vh;
  display: flex;
  flex-direction: column;
  align-items: center;
  justify-content: center;
  gap: 0.75rem;
  font-family: system-ui, sans-serif;
  background: #0e1621;
  color: #e8eef5;
  text-align: center;
  padding: 1rem;
}
h1 {
  margin: 0;
  font-size: 2rem;
}
.tagline {
  margin: 0;
  opacity: 0.75;
}
.placeholder {
  margin: 1.5rem 0;
  padding: 1.25rem 2rem;
  border: 2px dashed #3d5a75;
  border-radius: 1rem;
  color: #7fa8cc;
}
footer {
  position: fixed;
  bottom: 1rem;
  font-size: 0.8rem;
  opacity: 0.5;
}
</style>
