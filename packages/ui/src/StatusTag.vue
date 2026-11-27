<template>
  <span class="cp-tag" :data-tone="tone">{{ label }}</span>
</template>

<script setup lang="ts">
import { computed } from 'vue'

const props = defineProps<{
  status?: string
  text?: string
}>()

const label = computed(() => props.text || props.status || '')

const tone = computed(() => {
  const s = (props.status || '').toUpperCase()
  if (s === 'COMPLETED' || s === 'PUBLISHED' || s === 'AC' || s === 'OK') return 'ok'
  if (s === 'SYSTEM_ERROR' || s === 'FAILED' || s === 'REJECTED') return 'danger'
  if (s === 'RUNNING' || s === 'QUEUED' || s === 'PENDING' || s === 'PENDING_REVIEW' || s === 'WA') return 'warn'
  return 'neutral'
})
</script>

<style scoped>
.cp-tag {
  display: inline-block;
  padding: 0.12rem 0.5rem;
  border-radius: 999px;
  font-size: 0.75rem;
  background: #e8eeeb;
  color: #1a2421;
}
.cp-tag[data-tone='ok'] { background: #d7ebe0; color: #1d6b43; }
.cp-tag[data-tone='warn'] { background: #f3e6cf; color: #8a5a12; }
.cp-tag[data-tone='danger'] { background: #f3d6d6; color: #8f2d2d; }
</style>
