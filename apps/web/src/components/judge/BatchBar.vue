<template>
  <div class="batch-bar">
    <label class="all">
      <input
        type="checkbox"
        :checked="allChecked"
        :indeterminate.prop="indeterminate"
        :disabled="busy || !selectable"
        @change="$emit('select-all', !allChecked)"
      />
      <span>全选</span>
    </label>
    <span class="count">已选 <b>{{ selected }}</b> / {{ selectable }}</span>
    <span v-if="blocked > 0" class="hint">{{ blocked }} 条判题中，暂不可选</span>
    <span class="grow"></span>
    <button class="btn ghost sm" type="button" :disabled="busy" @click="$emit('exit')">退出批量</button>
    <button class="btn sm danger" type="button" :disabled="busy || !selected" @click="$emit('delete')">
      {{ busy ? '删除中…' : `删除选中（${selected}）` }}
    </button>
  </div>
</template>

<script setup lang="ts">
import { computed } from 'vue'

const props = defineProps<{
  /** 当前列表全部条数 */
  total: number
  /** 可勾选的条数（排除判题中的） */
  selectable: number
  /** 已勾选条数 */
  selected: number
  /** 请求进行中：按钮与复选框全部禁用，避免连点 */
  busy?: boolean
}>()

defineEmits<{
  (e: 'select-all', next: boolean): void
  (e: 'delete'): void
  (e: 'exit'): void
}>()

const blocked = computed(() => Math.max(0, props.total - props.selectable))
const allChecked = computed(() => props.selectable > 0 && props.selected >= props.selectable)
const indeterminate = computed(() => props.selected > 0 && props.selected < props.selectable)
</script>

<style scoped>
.batch-bar {
  display: flex;
  align-items: center;
  flex-wrap: wrap;
  gap: 10px;
  padding: 9px 14px;
  margin: 0 0 10px;
  border: 1px solid var(--line);
  border-radius: var(--radius-sm, 8px);
  background: var(--surface-soft);
  font-size: 12.5px;
  color: var(--ink2);
}
.all {
  display: inline-flex;
  align-items: center;
  gap: 6px;
  cursor: pointer;
  user-select: none;
}
.all input,
.pick input {
  accent-color: var(--brand);
  width: 14px;
  height: 14px;
  margin: 0;
  cursor: pointer;
}
.all input:disabled { cursor: not-allowed; }
.count b { color: var(--ink); font-weight: 650; }
.hint { color: var(--faint); }
.grow { flex: 1 1 auto; }
.danger {
  color: var(--danger);
  border-color: color-mix(in srgb, var(--danger) 34%, var(--line));
  background: color-mix(in srgb, var(--danger) 8%, transparent);
}
.danger:hover:not(:disabled) {
  color: var(--danger);
  border-color: color-mix(in srgb, var(--danger) 50%, var(--line));
  background: color-mix(in srgb, var(--danger) 16%, transparent);
}
.danger:disabled {
  color: var(--faint);
  border-color: var(--line-soft);
  background: var(--line-soft);
}
@media (max-width: 680px) {
  .batch-bar { padding: 9px 12px; }
  .grow { display: none; }
  .batch-bar > .btn { flex: 1 1 auto; }
}
</style>
