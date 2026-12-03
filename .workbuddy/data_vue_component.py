# -*- coding: utf-8 -*-
"""Vue 组件与状态入门：2 章 2 节 -> 8 章 16 节。

复用既有课时 slug：vue-sfc-props / vue-reactivity-basics。
代码块语言只用前端高亮白名单：html / javascript / json。
"""

CHAPTERS = []

# ── 第 1 章 ─────────────────────────────────────────────
CHAPTERS.append({
    'title': '从组件开始看',
    'lessons': [
        {
            'slug': 'vue-sfc-props',
            'title': '单文件组件与 Props',
            'blocks': [
                ('PARAGRAPH', None, None,
                 'Vue 的基本单位是组件：一块可复用的界面 + 状态 + 行为。'
                 '单文件组件（SFC）把模板、脚本、样式放在同一个 `.vue` 文件里，'
                 '构建工具再拆成浏览器能跑的模块。'
                 '父组件通过 Props 向下传只读数据，子组件用 emit 向上通知事件——'
                 '这是 Vue 里最稳、也最该先练熟的数据流。'),
                ('CODE', 'html', '最小 SFC',
                 '<script setup>\n'
                 'const props = defineProps({\n'
                 '  title: { type: String, required: true },\n'
                 '  count: { type: Number, default: 0 },\n'
                 '})\n'
                 'const emit = defineEmits([\'select\'])\n'
                 '</script>\n'
                 '\n'
                 '<template>\n'
                 '  <button type="button" @click="emit(\'select\', props.count)">\n'
                 '    {{ title }} · {{ count }}\n'
                 '  </button>\n'
                 '</template>\n'
                 '\n'
                 '<!-- Props 是只读输入；不要在子组件里改 props.title -->'),
                ('TABLE', None, 'Props 声明要点',
                 '| 项 | 建议 | 原因 |\n'
                 '| --- | --- | --- |\n'
                 '| 类型 | 写 `type` | 开发期警告，少踩静默 undefined |\n'
                 '| 必填 | `required: true` | 缺传立刻暴露调用方错误 |\n'
                 '| 默认值 | 对象/数组用工厂函数 | 避免多实例共享同一引用 |\n'
                 '| 校验 | `validator` | 枚举、范围等业务约束 |\n'
                 '\n'
                 '默认值若写成 `default: []`，所有组件实例会共享同一个数组引用，'
                 '一改全改——这是最常见的 Props 坑。'),
                ('PARAGRAPH', None, None,
                 '模板里用 `{{ title }}` 或 `props.title` 都可以；'
                 '`script setup` 里必须通过 `props.xxx` 访问，不能直接写未解构的裸名字'
                 '（除非你显式解构并接受失去响应式的代价）。'
                 '需要解构又要保持响应式时，用 `toRefs(props)`。'),
                ('TIP', None, '先把边界画清楚',
                 '组件边界问题九成出在「子组件偷偷改了父数据」。'
                 '约定：Props 只读；要改状态就 emit 事件，让持有状态的那一层改。'
                 '这一条练熟了，再学 provide/inject、Pinia 都不容易乱。'),
            ],
        },
        {
            'slug': 'vue-template-basics',
            'title': '模板语法与条件列表',
            'blocks': [
                ('PARAGRAPH', None, None,
                 '模板是声明式的：你描述「界面和状态的关系」，Vue 负责在状态变化时更新 DOM。'
                 '常用指令：`v-if` / `v-else` 做条件渲染，`v-show` 只切 CSS 显示，'
                 '`v-for` 遍历列表，`v-bind`（`:attr`）绑属性，`v-on`（`@event`）绑事件。'),
                ('CODE', 'html', '条件与列表',
                 '<script setup>\n'
                 'import { ref } from \'vue\'\n'
                 'const show = ref(true)\n'
                 'const items = ref([\n'
                 '  { id: 1, name: \'Java\' },\n'
                 '  { id: 2, name: \'Vue\' },\n'
                 '])\n'
                 '</script>\n'
                 '\n'
                 '<template>\n'
                 '  <p v-if="show">可见</p>\n'
                 '  <p v-else>隐藏逻辑分支</p>\n'
                 '  <ul>\n'
                 '    <li v-for="it in items" :key="it.id">{{ it.name }}</li>\n'
                 '  </ul>\n'
                 '</template>'),
                ('TABLE', None, 'v-if 与 v-show',
                 '| | v-if | v-show |\n'
                 '| --- | --- | --- |\n'
                 '| DOM | 条件为假时不渲染 | 始终在 DOM，用 display 切换 |\n'
                 '| 切换成本 | 高（销毁/重建） | 低 |\n'
                 '| 首次成本 | 低（可能根本不创建） | 高（总要渲染） |\n'
                 '| 适用 | 很少切换、含重逻辑 | 频繁显隐的小块 UI |\n'
                 '\n'
                 '`v-for` 的 `:key` 必须稳定且唯一。用 index 当 key，'
                 '列表插入/删除时状态会错位到错误的那一行。'),
                ('PARAGRAPH', None, None,
                 '事件修饰符能少写样板代码：`@click.stop` 阻止冒泡，'
                 '`@submit.prevent` 阻止表单默认提交，`@keyup.enter` 只响应回车。'
                 '表单上优先用 `.prevent`，比在处理函数第一行写 `e.preventDefault()` 更直观。'),
                ('TIP', None, '列表 key 选业务 id',
                 '接口返回的主键、slug、稳定 UUID 都适合当 key。'
                 '只有静态、不会重排的列表才勉强用 index——'
                 '一旦涉及动画、局部状态或排序，立刻换成业务 id。'),
            ],
        },
        {
            'slug': 'vue-emit-events',
            'title': '事件向上通知',
            'blocks': [
                ('PARAGRAPH', None, None,
                 '子组件不该直接改父状态，而是「说出发生了什么」。'
                 '`defineEmits` 声明事件名，模板里 `$emit` / `emit(...)` 触发。'
                 '父组件用 `@event-name` 监听。事件名建议用过去式或动词短语：'
                 '`update:modelValue`、`select`、`submit`，避免 `onClick` 这种像原生句柄的名字。'),
                ('CODE', 'html', '自定义事件 + 校验载荷',
                 '<script setup>\n'
                 'const emit = defineEmits({\n'
                 '  select: (id) => typeof id === \'number\' && id > 0,\n'
                 '})\n'
                 'function onPick(id) {\n'
                 '  emit(\'select\', id)\n'
                 '}\n'
                 '</script>\n'
                 '\n'
                 '<!-- 父组件 -->\n'
                 '<!-- <ChildList @select="openDetail" /> -->'),
                ('PARAGRAPH', None, None,
                 '`v-model` 是语法糖：子组件声明 `modelValue` prop + `update:modelValue` 事件，'
                 '父组件写 `v-model="x"` 就等于 `:modelValue="x" @update:modelValue="x = $event"`。'
                 'Vue 3.4+ 可用 `defineModel()` 进一步缩短样板，但原理没变——仍是 props + emit。'),
                ('CODE', 'javascript', 'defineModel 等价写法',
                 '// 子组件\n'
                 'const model = defineModel({ type: String, default: \'\' })\n'
                 '// 模板：<input v-model="model" />\n'
                 '\n'
                 '// 展开后等价于：\n'
                 '// const props = defineProps({ modelValue: String })\n'
                 '// const emit = defineEmits([\'update:modelValue\'])\n'
                 '// 改 model 会自动 emit(\'update:modelValue\', next)'),
                ('TIP', None, '事件载荷保持小而明确',
                 '优先传 id、枚举、简单对象，不要把整个组件实例或巨大列表塞进事件。'
                 '载荷越大，父组件越难测，也越容易形成隐式耦合。'),
            ],
        },
    ],
})

# ── 第 2 章 ─────────────────────────────────────────────
CHAPTERS.append({
    'title': '响应式核心',
    'lessons': [
        {
            'slug': 'vue-reactivity-basics',
            'title': '响应式与计算属性',
            'blocks': [
                ('PARAGRAPH', None, None,
                 '响应式是 Vue 的发动机：改了状态，依赖它的界面自动更新。'
                 '`ref` 包装基本类型与任意值（模板里自动解包，脚本里用 `.value`）；'
                 '`reactive` 包装对象。`computed` 根据其它状态派生只读（或带 getter/setter）值，'
                 '带缓存——依赖不变就不重算。'),
                ('CODE', 'javascript', 'ref / reactive / computed',
                 'import { ref, reactive, computed } from \'vue\'\n'
                 '\n'
                 'const count = ref(0)\n'
                 'const user = reactive({ name: \'Ada\', score: 0 })\n'
                 '\n'
                 'const label = computed(() => `得分 ${user.score}`)\n'
                 'const doubled = computed({\n'
                 '  get: () => count.value * 2,\n'
                 '  set: (v) => { count.value = Math.floor(v / 2) },\n'
                 '})\n'
                 '\n'
                 'count.value++\n'
                 'user.score = 10'),
                ('TABLE', None, 'ref 与 reactive 怎么选',
                 '| | ref | reactive |\n'
                 '| --- | --- | --- |\n'
                 '| 基本类型 | 首选 | 不适合 |\n'
                 '| 对象 | 可以 | 可以 |\n'
                 '| 整体替换 | `x.value = next` | 不能直接换根对象 |\n'
                 '| 解构 | 要 `toRefs` | 要 `toRefs` |\n'
                 '\n'
                 '团队规范里常见做法：基本类型与「可能整体替换」的值用 `ref`，'
                 '表单对象用 `reactive` 或 `ref({})` 二选一，但不要混到难以预测。'),
                ('PARAGRAPH', None, None,
                 '模板中 `ref` 会自动解包，所以写 `{{ count }}` 而不是 `{{ count.value }}`。'
                 '在 `script` 里忘记 `.value` 是新手第一高频 bug：'
                 '比较的是 Ref 对象本身，永远不等于数字。'),
                ('TIP', None, '能 computed 就不要 watch 拼结果',
                 '派生展示文案、过滤列表、拼 class，优先 `computed`。'
                 '`watch` 适合「状态变了要发请求、写本地存储、跟外部系统同步」这类副作用。'),
            ],
        },
        {
            'slug': 'vue-computed-watch',
            'title': 'watch 与 watchEffect',
            'blocks': [
                ('PARAGRAPH', None, None,
                 '`watch` 显式指定依赖源，回调里拿 (newVal, oldVal)。'
                 '`watchEffect` 自动收集回调里用到的响应式依赖，立刻执行一次。'
                 '两者都能返回停止函数；组件卸载时若在 `setup` 里创建，会自动停。'),
                ('CODE', 'javascript', '三种常见写法',
                 'import { ref, watch, watchEffect } from \'vue\'\n'
                 '\n'
                 'const q = ref(\'\')\n'
                 'const page = ref(1)\n'
                 '\n'
                 '// 1) 侦听单个 ref\n'
                 'watch(q, (next, prev) => {\n'
                 '  console.log(\'query\', prev, \'->\', next)\n'
                 '})\n'
                 '\n'
                 '// 2) 侦听多个源\n'
                 'watch([q, page], () => {\n'
                 '  // 重新拉列表\n'
                 '})\n'
                 '\n'
                 '// 3) 自动收集依赖\n'
                 'watchEffect(() => {\n'
                 '  document.title = q.value ? `搜 ${q.value}` : \'题库\'\n'
                 '})'),
                ('TABLE', None, 'watch 选项',
                 '| 选项 | 作用 |\n'
                 '| --- | --- |\n'
                 '| `immediate` | 立刻以当前值跑一次回调 |\n'
                 '| `deep` | 深侦听对象内部变化 |\n'
                 '| `flush: \'post\'` | DOM 更新后再跑（量尺寸时常用） |\n'
                 '| `once` | 只触发一次（Vue 3.4+） |\n'
                 '\n'
                 '对 `ref(对象)` 默认侦听的是 `.value` 引用变化；'
                 '要盯对象字段，传 getter：`watch(() => state.foo, ...)` 或开 `deep`。'),
                ('PARAGRAPH', None, None,
                 '异步请求务必处理竞态：后发的请求先返回时，用序号或 AbortController 丢弃过期结果。'
                 '否则搜索框输入「ab」时，「a」的结果可能覆盖「ab」的结果。'),
                ('TIP', None, '清理副作用',
                 '`watch` 回调若启动定时器或订阅，返回一个清理函数，'
                 '或在下次回调前手动清。组件卸载后仍跑的请求是内存泄漏与报错的温床。'),
            ],
        },
        {
            'slug': 'vue-reactive-pitfalls',
            'title': '响应式常见坑',
            'blocks': [
                ('PARAGRAPH', None, None,
                 '响应式「不更新」十有八九是丢了追踪：'
                 '解构切断了代理、用普通变量存中间结果、'
                 '或直接替换了 `reactive` 的根对象。'
                 '先确认「读」发生在效果函数或渲染过程中，再确认「写」写的是同一个代理。'),
                ('CODE', 'javascript', '会丢响应式的写法',
                 'import { reactive, toRefs, ref } from \'vue\'\n'
                 '\n'
                 'const state = reactive({ n: 1 })\n'
                 '// 坏：解构后 n 是普通 number\n'
                 'let { n } = state\n'
                 'n++  // 界面不更新\n'
                 '\n'
                 '// 好：保留响应式引用\n'
                 'const { n: nRef } = toRefs(state)\n'
                 'nRef.value++\n'
                 '\n'
                 '// 坏：替换 reactive 根\n'
                 '// state = reactive({ n: 2 })\n'
                 '// 好：用 Object.assign 或改用 ref\n'
                 'const box = ref({ n: 1 })\n'
                 'box.value = { n: 2 }'),
                ('TABLE', None, '排障清单',
                 '| 现象 | 先查 |\n'
                 '| --- | --- |\n'
                 '| 改了值界面不动 | 是否忘了 `.value` / 是否解构丢代理 |\n'
                 '| 只更新一次 | watch 是否写错依赖；请求是否被竞态覆盖 |\n'
                 '| 数组变更无感 | 是否用下标赋值老坑（Vue 3 已支持）；是否换了新数组没赋回 |\n'
                 '| 大对象卡顿 | 是否 deep watch 过大；能否拆细状态 |\n'
                 '\n'
                 'Vue DevTools 的组件面板能看到当前 props/state，'
                 '比在模板里盲目加 `console.log` 快。'),
                ('PARAGRAPH', None, None,
                 '把「不可序列化」的东西（Map、类实例、带循环引用的对象）硬塞进 `reactive`，'
                 '有时能跑，但持久化、SSR、时间旅行调试会痛苦。'
                 '这类对象更适合放进 `shallowRef`，由你显式触发更新。'),
                ('TIP', None, '先复现再加魔法',
                 '遇到不更新，先做一个最小复现：一个 ref、一个按钮、一行模板。'
                 '能复现就是用法问题；不能复现就往「异步时序 / 组件销毁」上查。'),
            ],
        },
    ],
})

# ── 第 3 章 ─────────────────────────────────────────────
CHAPTERS.append({
    'title': '组件通信',
    'lessons': [
        {
            'slug': 'vue-props-emit-flow',
            'title': '单向数据流',
            'blocks': [
                ('PARAGRAPH', None, None,
                 'Vue 推荐单向数据流：状态向下，事件向上。'
                 '跨越多层时，要么层层传 props/emit（繁琐但清晰），'
                 '要么把状态上提，要么用 provide/inject 或状态库。'
                 '选型标准不是「哪种时髦」，而是「谁拥有这份状态的写入权」。'),
                ('CODE', 'html', '中间层只做转发',
                 '<!-- Parent -->\n'
                 '<FilterBar :query="q" @update:query="q = $event" />\n'
                 '\n'
                 '<!-- FilterBar 内部再包 Input -->\n'
                 '<SearchInput :model-value="query" @update:model-value="$emit(\'update:query\', $event)" />'),
                ('PARAGRAPH', None, None,
                 '中间组件若只是转发 v-model，可用 `defineModel` 或显式透传。'
                 '不要在中间层「顺便改一下」再往下传——隐式变换会让调试时对不上输入输出。'),
                ('TABLE', None, '通信手段怎么选',
                 '| 场景 | 手段 |\n'
                 '| --- | --- |\n'
                 '| 父子 | props / emit / v-model |\n'
                 '| 隔代但局部 | provide / inject |\n'
                 '| 跨路由、多入口共享 | Pinia（或等价 store） |\n'
                 '| 偶发广播 | 慎用事件总线；优先状态上提 |\n'
                 '\n'
                 '事件总线能通，但依赖关系从模板里消失，三个月后没人敢删。'),
                ('TIP', None, '状态放在「改它的理由所在」那一层',
                 '搜索词属于列表页，就放列表页；主题属于整站，就放根布局或 store。'
                 '放错层会导致无意义的透传或到处读取全局。'),
            ],
        },
        {
            'slug': 'vue-provide-inject',
            'title': 'provide 与 inject',
            'blocks': [
                ('PARAGRAPH', None, None,
                 '`provide` / `inject` 让祖先向后代注入依赖，中间组件不必知情。'
                 '适合主题、当前用户、表单上下文这类「整棵子树都需要」的值。'
                 '注入的若是响应式对象，后代改字段会影响祖先——权限要约定清楚。'),
                ('CODE', 'javascript', '注入响应式主题',
                 '// 祖先\n'
                 'import { provide, ref } from \'vue\'\n'
                 'const theme = ref(\'light\')\n'
                 'provide(\'theme\', theme)\n'
                 '\n'
                 '// 任意后代\n'
                 'import { inject } from \'vue\'\n'
                 'const theme = inject(\'theme\', ref(\'light\')) // 第二参是默认值\n'
                 '\n'
                 '// 建议用 Symbol 当 key，避免字符串冲突\n'
                 'export const ThemeKey = Symbol(\'theme\')\n'
                 'provide(ThemeKey, theme)\n'
                 'inject(ThemeKey)'),
                ('PARAGRAPH', None, None,
                 '默认值很重要：库组件被单独挂载时不应崩溃。'
                 '`inject` 找不到 key 又没有默认值会得到 `undefined`，'
                 '后续解包 `.value` 就会炸。'),
                ('TIP', None, '不要用它替代明确的 props',
                 '两个组件的明确契约仍应用 props。'
                 'provide/inject 是「跨层的环境」，不是「省事的全局变量」。'),
            ],
        },
    ],
})

# ── 第 4 章 ─────────────────────────────────────────────
CHAPTERS.append({
    'title': '组合式 API',
    'lessons': [
        {
            'slug': 'vue-script-setup',
            'title': 'script setup 写法',
            'blocks': [
                ('PARAGRAPH', None, None,
                 '`<script setup>` 是 Vue 3 单文件组件的推荐写法：'
                 '顶层绑定自动暴露给模板，组件更短，TypeScript 也更顺。'
                 '仍可用普通 `<script>` 声明具名导出或跑仅一次的副作用。'),
                ('CODE', 'html', 'setup 与普通 script 并存',
                 '<script>\n'
                 'export default { name: \'UserCard\' }\n'
                 '</script>\n'
                 '\n'
                 '<script setup>\n'
                 'import { ref } from \'vue\'\n'
                 'const open = ref(false)\n'
                 '</script>\n'
                 '\n'
                 '<template>\n'
                 '  <div v-if="open">...</div>\n'
                 '</template>'),
                ('TABLE', None, '常用编译宏',
                 '| 宏 | 作用 |\n'
                 '| --- | --- |\n'
                 '| `defineProps` | 声明 props |\n'
                 '| `defineEmits` | 声明事件 |\n'
                 '| `defineModel` | v-model 简写 |\n'
                 '| `defineExpose` | 向父组件暴露方法/字段 |\n'
                 '| `withDefaults` | 给类型声明式 props 补默认值 |\n'
                 '\n'
                 '这些宏只在编译期存在，不必从 `vue` 里 import。'),
                ('PARAGRAPH', None, None,
                 '`defineExpose` 默认不暴露任何东西——这是好事。'
                 '父组件用 `ref` 调子方法应是例外（聚焦输入框、重置表单），'
                 '而不是日常数据通道。'),
                ('TIP', None, '一个文件一件事',
                 'SFC 超过三四百行，通常该拆子组件或抽 composable。'
                 'setup 不是把所有逻辑堆进一个文件的许可证。'),
            ],
        },
        {
            'slug': 'vue-composables',
            'title': '抽取 composable',
            'blocks': [
                ('PARAGRAPH', None, None,
                 'composable 是「带响应式的工具函数」，约定以 `useXxx` 命名。'
                 '把可复用的状态与副作用挪出去，组件只保留编排。'
                 '和混入（mixin）不同，依赖关系一目了然，也没有隐式合并冲突。'),
                ('CODE', 'javascript', 'useToggle 示例',
                 'import { ref } from \'vue\'\n'
                 '\n'
                 'export function useToggle(initial = false) {\n'
                 '  const on = ref(initial)\n'
                 '  function toggle() { on.value = !on.value }\n'
                 '  function open() { on.value = true }\n'
                 '  function close() { on.value = false }\n'
                 '  return { on, toggle, open, close }\n'
                 '}\n'
                 '\n'
                 '// 组件内\n'
                 '// const { on, toggle } = useToggle()'),
                ('PARAGRAPH', None, None,
                 'composable 内部创建的 `watch` / 生命周期钩子，'
                 '会绑定到调用它的组件实例。'
                 '因此只能在 `setup` 同步调用链里使用，'
                 '不要塞进异步回调再调用 `useXxx()`。'),
                ('TIP', None, '返回值保持稳定结构',
                 '始终返回同一形状的对象或元组，方便解构。'
                 '不要有时返回 ref、有时返回裸值，调用方会疯。'),
            ],
        },
    ],
})

# ── 第 5 章 ─────────────────────────────────────────────
CHAPTERS.append({
    'title': '插槽与内置能力',
    'lessons': [
        {
            'slug': 'vue-slots-basics',
            'title': '默认插槽与具名插槽',
            'blocks': [
                ('PARAGRAPH', None, None,
                 '插槽让父组件把一块模板「填进」子组件预留的坑位。'
                 '默认插槽写在子组件的 `<slot>`；具名插槽用 `<slot name="footer">`，'
                 '父侧用 `<template #footer>`。作用域插槽还能把子组件的数据回传给父模板。'),
                ('CODE', 'html', '卡片插槽',
                 '<!-- Card.vue -->\n'
                 '<article class="card">\n'
                 '  <header><slot name="title">标题</slot></header>\n'
                 '  <div class="body"><slot /></div>\n'
                 '  <footer><slot name="footer" /></footer>\n'
                 '</article>\n'
                 '\n'
                 '<!-- 父组件 -->\n'
                 '<Card>\n'
                 '  <template #title>本周计划</template>\n'
                 '  <p>完成两道题</p>\n'
                 '  <template #footer>\n'
                 '    <button type="button">开始</button>\n'
                 '  </template>\n'
                 '</Card>'),
                ('CODE', 'html', '作用域插槽',
                 '<!-- List.vue -->\n'
                 '<ul>\n'
                 '  <li v-for="row in rows" :key="row.id">\n'
                 '    <slot name="row" :row="row" :index="row.id" />\n'
                 '  </li>\n'
                 '</ul>\n'
                 '\n'
                 '<!-- 父：拿到 row 自己决定怎么渲染 -->\n'
                 '<List :rows="rows">\n'
                 '  <template #row="{ row }">\n'
                 '    <strong>{{ row.title }}</strong>\n'
                 '  </template>\n'
                 '</List>'),
                ('TIP', None, '插槽默认内容当文档',
                 '给 `<slot>` 写上合理的默认内容，既是降级 UI，也是给使用者的示例。'),
            ],
        },
        {
            'slug': 'vue-teleport-keepalive',
            'title': 'Teleport 与 KeepAlive',
            'blocks': [
                ('PARAGRAPH', None, None,
                 '`Teleport` 把组件 DOM 挂到别处（常见是 `body`），解决弹层被 `overflow: hidden` 裁切的问题。'
                 '`KeepAlive` 缓存动态组件实例，切走不销毁，再回来保留状态——'
                 '适合 tab、多步骤表单，但要控制缓存数量与内存。'),
                ('CODE', 'html', '模态框传送到 body',
                 '<Teleport to="body">\n'
                 '  <div v-if="open" class="modal" role="dialog">...</div>\n'
                 '</Teleport>\n'
                 '\n'
                 '<KeepAlive :max="5">\n'
                 '  <component :is="current" />\n'
                 '</KeepAlive>'),
                ('PARAGRAPH', None, None,
                 '被 `KeepAlive` 缓存的组件会多两个钩子：`onActivated` / `onDeactivated`。'
                 '把「每次可见都要刷新」的逻辑放进 `onActivated`，'
                 '不要只写在 `onMounted`——第二次进入不会再次挂载。'),
                ('TIP', None, '弹层记得补无障碍',
                 'Teleport 出去的对话框要有 `role`、焦点陷阱与 Esc 关闭，'
                 '否则键盘与读屏用户会卡在背景页。'),
            ],
        },
    ],
})

# ── 第 6 章 ─────────────────────────────────────────────
CHAPTERS.append({
    'title': '路由与页面',
    'lessons': [
        {
            'slug': 'vue-router-basics',
            'title': 'Vue Router 基础',
            'blocks': [
                ('PARAGRAPH', None, None,
                 '前端路由把 URL 映射到组件，不靠整页刷新。'
                 'Vue Router 支持历史模式与 hash 模式；历史模式需要服务端把未知路径回退到 `index.html`。'
                 '路由表集中管理页面入口，比到处 `if (path)` 清晰。'),
                ('CODE', 'javascript', '最小路由表',
                 'import { createRouter, createWebHistory } from \'vue-router\'\n'
                 '\n'
                 'const router = createRouter({\n'
                 '  history: createWebHistory(),\n'
                 '  routes: [\n'
                 '    { path: \'/\', component: () => import(\'./Home.vue\') },\n'
                 '    { path: \'/problems/:slug\', component: () => import(\'./Problem.vue\'), props: true },\n'
                 '  ],\n'
                 '})\n'
                 '\n'
                 'export default router'),
                ('PARAGRAPH', None, None,
                 '`props: true` 把路由参数当成组件 props 传入，组件更易测。'
                 '懒加载用动态 `import()`，首包更小；注意加载态与错误边界。'),
                ('TIP', None, '命名路由少写死路径',
                 '`router.push({ name: \'problem\', params: { slug } })` '
                 '比拼字符串路径更抗重构。'),
            ],
        },
        {
            'slug': 'vue-route-guards',
            'title': '导航守卫与元信息',
            'blocks': [
                ('PARAGRAPH', None, None,
                 '守卫在导航确认前后插入逻辑：登录校验、未保存提示、埋点。'
                 '`meta` 字段可挂 `requiresAuth`、标题等，守卫里统一读取。'
                 '异步守卫记得调用 `next` 或返回明确结果，否则导航会挂起。'),
                ('CODE', 'javascript', '全局前置守卫',
                 'router.beforeEach((to) => {\n'
                 '  if (to.meta.requiresAuth && !isLogin()) {\n'
                 '    return { path: \'/login\', query: { redirect: to.fullPath } }\n'
                 '  }\n'
                 '})\n'
                 '\n'
                 '// 路由表\n'
                 '// { path: \'/account\', meta: { requiresAuth: true }, component: Account }'),
                ('PARAGRAPH', None, None,
                 '组件内守卫 `onBeforeRouteLeave` 适合「表单脏了就确认」。'
                 '不要在守卫里做超长请求；慢逻辑放页面内并给取消按钮。'),
                ('TIP', None, 'redirect 防开放重定向',
                 '登录后跳回 `redirect` 时校验必须是站内相对路径，'
                 '拒绝 `//evil.com` 这类协议相对 URL。'),
            ],
        },
    ],
})

# ── 第 7 章 ─────────────────────────────────────────────
CHAPTERS.append({
    'title': '工程化入门',
    'lessons': [
        {
            'slug': 'vue-vite-project',
            'title': 'Vite 创建与目录',
            'blocks': [
                ('PARAGRAPH', None, None,
                 '官方推荐用 Vite 创建 Vue 项目：开发时按需编译，冷启动快。'
                 '常见目录：`src/views` 页面、`src/components` 复用组件、'
                 '`src/composables` 逻辑复用、`src/router`、`src/stores`。'
                 '别把所有东西平铺在 `components` 里。'),
                ('CODE', 'javascript', 'vite.config 片段',
                 'import { defineConfig } from \'vite\'\n'
                 'import vue from \'@vitejs/plugin-vue\'\n'
                 'import path from \'node:path\'\n'
                 '\n'
                 'export default defineConfig({\n'
                 '  plugins: [vue()],\n'
                 '  resolve: {\n'
                 '    alias: { \'@\': path.resolve(__dirname, \'src\') },\n'
                 '  },\n'
                 '  server: { port: 5173, proxy: { \'/api\': \'http://localhost:8080\' } },\n'
                 '})'),
                ('PARAGRAPH', None, None,
                 '环境变量以 `VITE_` 前缀暴露给前端；不要把密钥写进可被打包的变量。'
                 '接口基址、特性开关可以进 env；数据库密码永远不行。'),
                ('TIP', None, '代理只服务本地开发',
                 '生产环境由网关或同域反代处理 `/api`，'
                 '不要假设浏览器还能读到 Vite 的 `server.proxy`。'),
            ],
        },
        {
            'slug': 'vue-style-and-assets',
            'title': '样式与资源',
            'blocks': [
                ('PARAGRAPH', None, None,
                 'SFC 里 `<style scoped>` 给选择器加唯一属性，降低样式泄漏。'
                 '改子组件根元素可用 `:deep()`；全局样式放单独入口 CSS。'
                 '静态资源放 `public/`（按原样拷贝）或 `src/assets/`（经构建处理）。'),
                ('CODE', 'html', 'scoped 与 deep',
                 '<style scoped>\n'
                 '.card { padding: 12px; }\n'
                 '.card :deep(a) { color: var(--brand); }\n'
                 '</style>'),
                ('PARAGRAPH', None, None,
                 '主题色、字号用 CSS 变量集中管理，组件内少写死色值。'
                 '这样深色模式与品牌换肤只改一层变量。'),
                ('TIP', None, '图片给宽高或 aspect-ratio',
                 '避免布局抖动；大图用合适分辨率，列表缩略图不要塞原图。'),
            ],
        },
    ],
})

# ── 第 8 章 ─────────────────────────────────────────────
CHAPTERS.append({
    'title': '自测与面试',
    'lessons': [
        {
            'slug': 'vue-checklist',
            'title': '自测清单',
            'blocks': [
                ('PARAGRAPH', None, None,
                 '学完本课，不看笔记应能独立完成：拆一个列表+详情、'
                 '用 v-model 做筛选、抽一个 composable、配一条需登录的路由。'
                 '下列清单用于查漏，不会的回去对应章节补。'),
                ('TABLE', None, '能力清单',
                 '| 能力 | 自测问题 |\n'
                 '| --- | --- |\n'
                 '| Props/Emit | 能否不改 props 完成父子同步？ |\n'
                 '| 响应式 | ref 与 reactive 各适合什么？ |\n'
                 '| computed/watch | 派生用哪个？副作用用哪个？ |\n'
                 '| 插槽 | 具名与作用域插槽区别？ |\n'
                 '| 路由 | 懒加载怎么写？守卫里如何跳登录？ |\n'
                 '| 工程 | Vite 别名与 env 前缀规则？ |\n'
                 '\n'
                 '答不上来的条目，对着章节做一道小练习再往下。'),
                ('PARAGRAPH', None, None,
                 '练习建议：把「计数器」扩成「可筛选的题目列表」，'
                 '状态放页面，筛选条做成子组件，详情路由带 slug。'),
                ('TIP', None, '用真实小项目收口',
                 '文档例子都会，不等于会排错。'
                 '自己从零搭一页，比再看一遍教程有效。'),
            ],
        },
        {
            'slug': 'vue-interview-qa',
            'title': '面试常问',
            'blocks': [
                ('PARAGRAPH', None, None,
                 '面试官常从「原理 + 实践取舍」两边问。'
                 '答响应式时能说到依赖收集与触发更新即可，不必背源码行号；'
                 '答组件通信时要能说明为什么优先单向数据流。'),
                ('TABLE', None, '高频问答提纲',
                 '| 问题 | 回答要点 |\n'
                 '| --- | --- |\n'
                 '| ref vs reactive | 基本类型与可整体替换用 ref；注意解构 |\n'
                 '| computed vs watch | 派生缓存 vs 副作用 |\n'
                 '| key 的作用 | 复用/重排身份；勿滥用 index |\n'
                 '| v-if vs v-show | 销毁重建 vs CSS 显隐 |\n'
                 '| 为何不用事件总线 | 依赖隐式，难维护 |\n'
                 '| KeepAlive | 缓存实例；activated 钩子 |\n'
                 '\n'
                 '追问常落在「你在项目里怎么踩坑再修好」——准备一个真实例子。'),
                ('PARAGRAPH', None, None,
                 '项目经历里谈 Vue，请落到可验证事实：'
                 '包体积优化了多少、首屏指标、如何拆路由与组件边界。'
                 '空泛的「熟练使用 Vue3」没有区分度。'),
                ('TIP', None, '别背版本号清单',
                 '记清你用过的特性（script setup、defineModel、Pinia）和取舍原因，'
                 '比背「Vue 3.x 有哪些 API」更有用。'),
            ],
        },
    ],
})

COURSE = {
    'slug': 'vue-component-basics',
    'name': 'Vue 组件与状态入门',
    'source_url': 'https://vuejs.org/guide/essentials/component-basics.html',
    'license': '演示内容·基于 Vue 官方文档重写的示例·仅供训练',
    'renames': [
        ('组件基础', '从组件开始看'),
        ('状态与组合', '响应式核心'),
    ],
    'chapters': CHAPTERS,
}
