# -*- coding: utf-8 -*-
"""TypeScript 前端基础：1 章 2 节 -> 8 章 16 节。

复用既有课时：ts-primitives-union / ts-props-typing。
代码语言用 typescript / javascript / json / html。
"""

CHAPTERS = []

CHAPTERS.append({
    'title': '类型怎么帮你',
    'lessons': [
        {
            'slug': 'ts-why-types',
            'title': '为什么前端需要类型',
            'blocks': [
                ('PARAGRAPH', None, None,
                 'JavaScript 灵活，也容易在「运行时才发现 undefined」。'
                 'TypeScript 把一部分错误前移到编辑与编译期：'
                 '改字段名时调用方立刻报错，接口契约写在类型里而不是口头约定。'
                 '它不是要消灭所有动态性，而是让边界（组件 props、API 响应、配置）变硬。'),
                ('TABLE', None, '类型能挡什么',
                 '| 问题 | 无类型时 | 有类型时 |\n'
                 '| --- | --- | --- |\n'
                 '| 字段拼错 | 运行才炸 | 编辑器红线 |\n'
                 '| 可选值没判空 | 偶发白屏 | 强制收窄 |\n'
                 '| 枚举写飞 | 静默逻辑错 | 联合类型拒绝 |\n'
                 '| 重构改名 | 靠全局搜 | 编译器列清单 |\n'
                 '\n'
                 '类型的成本是「多写一点声明」；收益是「少开几次生产事故会」。'
                 '校招项目里，能讲清这个取舍比背语法清单更加分。'),
                ('CODE', 'typescript', '同一逻辑的对比',
                 '// JS：调用方传错要到点击才发现\n'
                 'function label(d) {\n'
                 '  return d.toLowerCase()\n'
                 '}\n'
                 'label(undefined) // 运行时 TypeError\n'
                 '\n'
                 '// TS：非法值进不来\n'
                 'type Difficulty = \'BEGINNER\' | \'INTERMEDIATE\' | \'ADVANCED\'\n'
                 'function labelTs(d: Difficulty) {\n'
                 '  return d.toLowerCase()\n'
                 '}\n'
                 '// labelTs(\'easy\') // 编译错误'),
                ('PARAGRAPH', None, None,
                 '渐进采用：可以先 `allowJs`，给边界文件加类型；'
                 '不必第一天全量 `strict`。但新代码建议开 `strictNullChecks`，'
                 '否则 `null` 问题大半还在。'),
                ('TIP', None, '类型是文档的一部分',
                 '好的类型能让读代码的人少翻一层 README。'
                 '如果类型全是 `any`，等于没写。'),
            ],
        },
        {
            'slug': 'ts-primitives-union',
            'title': '原始类型与联合类型',
            'blocks': [
                ('PARAGRAPH', None, None,
                 '`string` / `number` / `boolean` / `bigint` / `symbol` 是原始类型。'
                 '联合类型（union）用 `|` 列出合法取值；'
                 '字面量联合（`\'easy\' | \'hard\'`）比宽泛的 `string` 更能表达业务枚举。'
                 '`unknown` 表示「有值但先别用」，必须收窄；`any` 关闭检查，尽量少用。'),
                ('CODE', 'typescript', '联合与收窄',
                 'type Difficulty = \'BEGINNER\' | \'INTERMEDIATE\' | \'ADVANCED\'\n'
                 '\n'
                 'function label(d: Difficulty) {\n'
                 '  return d.toLowerCase()\n'
                 '}\n'
                 '\n'
                 'function parse(input: unknown): Difficulty {\n'
                 '  if (input === \'BEGINNER\' || input === \'INTERMEDIATE\' || input === \'ADVANCED\') {\n'
                 '    return input\n'
                 '  }\n'
                 '  return \'BEGINNER\'\n'
                 '}'),
                ('TABLE', None, 'unknown vs any',
                 '| | unknown | any |\n'
                 '| --- | --- | --- |\n'
                 '| 赋值给别人 | 需先收窄 | 随意 |\n'
                 '| 调方法 | 先判断类型 | 随意 |\n'
                 '| 含义 | 暂时未知 | 放弃检查 |\n'
                 '\n'
                 '从 JSON / 外部输入进来的值，优先标 `unknown` 再校验。'),
                ('PARAGRAPH', None, None,
                 '`null` 与 `undefined` 在 `strictNullChecks` 下不能赋给普通类型，'
                 '可选属性写成 `title?: string`（可能是 `undefined`）。'
                 '需要「明确空」时用 `string | null`，别和可选混用到说不清。'),
                ('TIP', None, '能用字面量联合就别用魔法字符串',
                 '散落的 `\'BEGINNER\'` 字符串改名困难。'
                 '抽成 `type` 或 `as const` 对象，一处改处处提示。'),
            ],
        },
    ],
})

CHAPTERS.append({
    'title': '对象、数组与函数',
    'lessons': [
        {
            'slug': 'ts-objects-arrays',
            'title': '接口与类型别名',
            'blocks': [
                ('PARAGRAPH', None, None,
                 '`interface` 与 `type` 都能描述对象形状。'
                 '接口可声明合并，适合对外库扩展；类型别名更适合联合、元组、映射类型。'
                 '团队里二选一并保持一致即可，不必教条。'),
                ('CODE', 'typescript', '描述一道题',
                 'interface Problem {\n'
                 '  id: number\n'
                 '  slug: string\n'
                 '  title: string\n'
                 '  difficulty: \'EASY\' | \'MEDIUM\' | \'HARD\'\n'
                 '  tags?: string[]\n'
                 '}\n'
                 '\n'
                 'type ProblemId = Problem[\'id\']\n'
                 'type PublicProblem = Pick<Problem, \'slug\' | \'title\' | \'difficulty\'>'),
                ('PARAGRAPH', None, None,
                 '数组写 `string[]` 或 `Array<string>` 等价。'
                 '只读数组用 `readonly string[]`，防止 `push` 误改共享数据。'
                 '元组 `[string, number]` 表达固定长度与位置含义。'),
                ('TIP', None, '先建模再堆字段',
                 '接口膨胀到二十个可选字段时，往往该拆成多个类型或用组合，'
                 '而不是继续加 `?`。'),
            ],
        },
        {
            'slug': 'ts-functions',
            'title': '函数类型与回调',
            'blocks': [
                ('PARAGRAPH', None, None,
                 '给函数参数和返回值写类型，比给中间变量打注解更值钱。'
                 '回调类型抽成别名，避免在 props 里复制长签名。'
                 '返回值若可能失败，用联合（`Result | null`）或 Result 对象，不要悄悄返回 `any`。'),
                ('CODE', 'typescript', '回调与泛型函数',
                 'type Mapper<T, R> = (item: T) => R\n'
                 '\n'
                 'function mapIds<T extends { id: number }>(rows: T[]): number[] {\n'
                 '  return rows.map((r) => r.id)\n'
                 '}\n'
                 '\n'
                 'async function loadProblem(slug: string): Promise<Problem | null> {\n'
                 '  const res = await fetch(`/api/v1/problems/${slug}`)\n'
                 '  if (!res.ok) return null\n'
                 '  return (await res.json()) as Problem\n'
                 '}'),
                ('PARAGRAPH', None, None,
                 '`as` 断言是「我比编译器更懂」——偶尔用于边界，'
                 '频繁使用说明校验缺失。能 `satisfies` 或收窄就别断言。'),
                ('TIP', None, 'Promise 要写结果类型',
                 '`async` 函数省略返回类型时，错误会沿调用链扩散。'
                 '对对外 API 包装函数显式写出 `Promise<...>`。'),
            ],
        },
    ],
})

CHAPTERS.append({
    'title': '收窄与守卫',
    'lessons': [
        {
            'slug': 'ts-narrowing',
            'title': '控制流收窄',
            'blocks': [
                ('PARAGRAPH', None, None,
                 '收窄（narrowing）让联合类型在分支里变成更具体的类型。'
                 '`typeof`、`in`、等值判断、`instanceof` 都能触发。'
                 '写好收窄，模板与业务代码里的可选链会少很多。'),
                ('CODE', 'typescript', '判别联合',
                 'type Ok = { ok: true; data: string }\n'
                 'type Err = { ok: false; error: string }\n'
                 'type Result = Ok | Err\n'
                 '\n'
                 'function message(r: Result) {\n'
                 '  if (r.ok) return r.data\n'
                 '  return r.error\n'
                 '}'),
                ('PARAGRAPH', None, None,
                 '自定义类型守卫：`function isProblem(x: unknown): x is Problem`。'
                 '返回 `true` 时，TS 在该分支把 `x` 当成 `Problem`。'
                 '守卫里要真做字段检查，不要恒返回 true。'),
                ('TIP', None, '早返回让收窄更清晰',
                 '先处理失败/空值再写主路径，比深层嵌套 if-else 更易读，也更利收窄。'),
            ],
        },
        {
            'slug': 'ts-nullish',
            'title': '空值与可选链',
            'blocks': [
                ('PARAGRAPH', None, None,
                 '`?.` 可选链在前置为 `null/undefined` 时短路；'
                 '`??` 空值合并只在 `null/undefined` 时用右侧（`0` 和 `\'\'` 保留）。'
                 '别把 `||` 当默认值工具——它会把合法的 `0` 吃掉。'),
                ('CODE', 'typescript', '?? 与 ||',
                 'const page = input.page ?? 1\n'
                 'const title = input.title ?? \'未命名\'\n'
                 '\n'
                 '// 坏：score 为 0 时被当成缺省\n'
                 '// const score = input.score || 100'),
                ('PARAGRAPH', None, None,
                 '非空断言 `!` 告诉编译器「这里一定有值」。'
                 '只有刚刚做过检查或框架保证存在时才用；'
                 '乱用等于把空指针延期到运行时。'),
                ('TIP', None, 'UI 层把空状态画出来',
                 '类型允许 `null` 时，界面要有对应空态，'
                 '不要只在类型上「允许空」却假设永远有数据。'),
            ],
        },
    ],
})

CHAPTERS.append({
    'title': '与 Vue 配合',
    'lessons': [
        {
            'slug': 'ts-props-typing',
            'title': '给组件 Props 写类型',
            'blocks': [
                ('PARAGRAPH', None, None,
                 '在 `<script setup lang="ts">` 里用 `defineProps<T>()` 描述 props。'
                 '类型是契约：改字段先改类型，再改所有调用方。'
                 '事件用 `defineEmits<{ change: [id: number] }>()`（元组语法）声明载荷。'),
                ('CODE', 'html', 'Vue SFC 中的 props 类型',
                 '<script setup lang="ts">\n'
                 'export interface Props {\n'
                 '  title: string\n'
                 '  count?: number\n'
                 '}\n'
                 'const props = withDefaults(defineProps<Props>(), {\n'
                 '  count: 0,\n'
                 '})\n'
                 'const emit = defineEmits<{ select: [id: number] }>()\n'
                 '</script>\n'
                 '\n'
                 '<template>\n'
                 '  <button type="button" @click="emit(\'select\', props.count)">\n'
                 '    {{ title }}\n'
                 '  </button>\n'
                 '</template>'),
                ('PARAGRAPH', None, None,
                 '运行时仍可能收到错误 props（尤其来自 JS 调用方）。'
                 '类型挡开发期；对关键路径可再加运行时校验或默认值。'),
                ('TIP', None, '导出 Props 接口',
                 '把 `Props` 导出，父组件或测试可以 `Partial<Props>` 复用，'
                 '避免两处手写漂移。'),
            ],
        },
        {
            'slug': 'ts-ref-reactive-types',
            'title': 'ref 与路由的类型',
            'blocks': [
                ('PARAGRAPH', None, None,
                 '`ref(0)` 可推断为 `Ref<number>`；起始为 `null` 时写 `ref<Problem | null>(null)`。'
                 '`reactive` 的类型跟对象字面量走；解构用 `toRefs` 保留类型。'
                 '路由参数默认是 `string | string[]`，要用时自己收窄。'),
                ('CODE', 'typescript', 'ref 与 route.params',
                 'import { ref } from \'vue\'\n'
                 'import { useRoute } from \'vue-router\'\n'
                 '\n'
                 'const problem = ref<Problem | null>(null)\n'
                 'const route = useRoute()\n'
                 'const slug = String(route.params.slug || \'\')'),
                ('PARAGRAPH', None, None,
                 '为路由加 `RouteRecordRaw` 与命名路由类型可增强补全；'
                 '中小项目先保证 params 收窄与 props 类型即可。'),
                ('TIP', None, '别给整个组件标 any',
                 '一个 `any` 会污染推导链。'
                 '局部实在推不出时，用更窄的 `unknown` + 守卫。'),
            ],
        },
    ],
})

CHAPTERS.append({
    'title': '泛型与工具类型',
    'lessons': [
        {
            'slug': 'ts-generics-basics',
            'title': '泛型入门',
            'blocks': [
                ('PARAGRAPH', None, None,
                 '泛型把「类型」参数化：同一个函数能处理多种形状，又保持关联。'
                 '`T extends { id: number }` 约束 T 必须有 id。'
                 '没有约束的泛型容易写成暗藏的 `any`。'),
                ('CODE', 'typescript', '列表响应泛型',
                 'interface Page<T> {\n'
                 '  items: T[]\n'
                 '  total: number\n'
                 '}\n'
                 '\n'
                 'async function getPage<T>(url: string): Promise<Page<T>> {\n'
                 '  const res = await fetch(url)\n'
                 '  return res.json() as Promise<Page<T>>\n'
                 '}\n'
                 '\n'
                 '// const data = await getPage<Problem>(\'/api/v1/problems\')'),
                ('PARAGRAPH', None, None,
                 '组件里少见「为泛型而泛型」。'
                 '优先在工具函数、容器类型、API 客户端上使用。'),
                ('TIP', None, '先写两个具体例子再抽象',
                 '过早泛型会让签名难读。'
                 '出现第三处复制粘贴再抽泛型通常更准。'),
            ],
        },
        {
            'slug': 'ts-utility-types',
            'title': '常用工具类型',
            'blocks': [
                ('PARAGRAPH', None, None,
                 '标准库提供 `Partial`、`Pick`、`Omit`、`Record`、`Required` 等。'
                 '用它们从已有模型派生变体，避免复制接口。'
                 '`Readonly` 适合配置对象，防止运行中被改。'),
                ('CODE', 'typescript', '从 Problem 派生',
                 'type ProblemDraft = Partial<Problem> & { title: string }\n'
                 'type ProblemCard = Pick<Problem, \'slug\' | \'title\' | \'difficulty\'>\n'
                 'type WithoutId = Omit<Problem, \'id\'>\n'
                 'type DiffLabel = Record<Problem[\'difficulty\'], string>'),
                ('TABLE', None, '速查',
                 '| 工具类型 | 作用 |\n'
                 '| --- | --- |\n'
                 '| Partial&lt;T&gt; | 所有字段可选 |\n'
                 '| Required&lt;T&gt; | 所有字段必填 |\n'
                 '| Pick&lt;T,K&gt; | 取子集 |\n'
                 '| Omit&lt;T,K&gt; | 去掉部分字段 |\n'
                 '| Record&lt;K,V&gt; | 键值映射 |\n'
                 '\n'
                 '表格里的尖括号在正文用 HTML 实体，避免被当成标签。'),
                ('TIP', None, '派生而不是平行维护',
                 '两份手写接口改一处忘一处是类型债务。'
                 '能 `Pick/Omit` 就别复制粘贴。'),
            ],
        },
    ],
})

CHAPTERS.append({
    'title': '对接 API',
    'lessons': [
        {
            'slug': 'ts-api-typing',
            'title': '给接口响应建模',
            'blocks': [
                ('PARAGRAPH', None, None,
                 '前端类型应描述「约定契约」，不是后端随便返回的超集。'
                 '为每个资源建类型，再为列表/详情/错误体分别建模。'
                 '运行时仍建议对关键字段做校验（或 zod 等），因为网络另一端不受你编译器约束。'),
                ('CODE', 'typescript', '统一包裹与错误',
                 'interface ApiResponse<T> {\n'
                 '  code: number\n'
                 '  message?: string\n'
                 '  data: T\n'
                 '}\n'
                 '\n'
                 'async function apiGet<T>(url: string): Promise<T> {\n'
                 '  const res = await fetch(url)\n'
                 '  const body = (await res.json()) as ApiResponse<T>\n'
                 '  if (!res.ok || body.code !== 0) {\n'
                 '    throw new Error(body.message || \'request failed\')\n'
                 '  }\n'
                 '  return body.data\n'
                 '}'),
                ('PARAGRAPH', None, None,
                 '错误不要用 `any` 接住再忽略。'
                 '业务错误与网络错误分开处理，UI 才能给出可操作提示。'),
                ('TIP', None, 'DTO 与页面模型可分离',
                 '接口字段丑陋时，在适配层映射成页面友好模型，'
                 '别让脏结构渗透到所有组件。'),
            ],
        },
        {
            'slug': 'ts-json-boundary',
            'title': 'JSON 边界校验',
            'blocks': [
                ('PARAGRAPH', None, None,
                 '`JSON.parse` 的结果是 `any`（严格项目可当作 `unknown`）。'
                 '边界上写守卫或 schema，通过后再交给业务。'
                 '这是「类型安全」真正落地的地方——单靠断言不够。'),
                ('CODE', 'typescript', '最小运行时守卫',
                 'function isProblem(x: unknown): x is Problem {\n'
                 '  if (!x || typeof x !== \'object\') return false\n'
                 '  const o = x as Record<string, unknown>\n'
                 '  return typeof o.slug === \'string\' && typeof o.title === \'string\'\n'
                 '}\n'
                 '\n'
                 'const raw: unknown = JSON.parse(text)\n'
                 'if (!isProblem(raw)) throw new Error(\'bad problem\')\n'
                 '// 此后 raw 是 Problem'),
                ('TIP', None, '本地存储同样是边界',
                 '`localStorage` 里的字符串也可能被用户或旧版本污染，'
                 '读出来按 `unknown` 处理再校验。'),
            ],
        },
    ],
})

CHAPTERS.append({
    'title': '工程配置',
    'lessons': [
        {
            'slug': 'tsconfig-basics',
            'title': 'tsconfig 关键项',
            'blocks': [
                ('PARAGRAPH', None, None,
                 '`tsconfig.json` 决定检查严格度与模块解析。'
                 '前端 Vite 项目常用 `strict: true`、`moduleResolution: bundler`、'
                 '`jsx` 按框架设置。'
                 '`skipLibCheck` 可加快检查，但不要用它掩盖自己的类型错误。'),
                ('CODE', 'json', '精简示例',
                 '{\n'
                 '  "compilerOptions": {\n'
                 '    "target": "ES2022",\n'
                 '    "module": "ESNext",\n'
                 '    "moduleResolution": "bundler",\n'
                 '    "strict": true,\n'
                 '    "noUnusedLocals": true,\n'
                 '    "paths": { "@/*": ["src/*"] }\n'
                 '  },\n'
                 '  "include": ["src/**/*.ts", "src/**/*.vue"]\n'
                 '}'),
                ('PARAGRAPH', None, None,
                 'CI 里跑 `vue-tsc --noEmit`（或 `tsc -b`），'
                 '避免「本地侥幸通过、合并后类型烂掉」。'),
                ('TIP', None, '一次只拧紧一档',
                 '老项目开 `strict` 会有大量报错。'
                 '可先 `strictNullChecks`，清完再开下一档。'),
            ],
        },
        {
            'slug': 'ts-vue-tsc',
            'title': 'vue-tsc 与编辑器',
            'blocks': [
                ('PARAGRAPH', None, None,
                 '`vue-tsc` 理解 `.vue` 文件，把模板里的类型错误也报出来。'
                 'VS Code / Cursor 装好 Vue 与 TS 插件后，'
                 '模板里用错 props 会直接红线——这是日常最高频的反馈环。'),
                ('PARAGRAPH', None, None,
                 '遇到「类型很慢」：缩小项目引用、避免巨型联合、'
                 '少用深度交叉类型。过慢本身也是设计信号。'),
                ('TIP', None, '红线不要留过夜',
                 '用 `// @ts-ignore` 堆债会指数增长。'
                 '临时忽略要写原因与拆除条件。'),
            ],
        },
    ],
})

CHAPTERS.append({
    'title': '自测与面试',
    'lessons': [
        {
            'slug': 'ts-checklist',
            'title': '自测清单',
            'blocks': [
                ('PARAGRAPH', None, None,
                 '学完应能：为列表接口建类型、给 Vue 组件写 props/emits、'
                 '用收窄处理联合、在边界校验 JSON，并在 CI 跑类型检查。'),
                ('TABLE', None, '能力清单',
                 '| 能力 | 自测 |\n'
                 '| --- | --- |\n'
                 '| 联合类型 | 能否挡住非法枚举？ |\n'
                 '| 收窄 | 判别联合写得出吗？ |\n'
                 '| Vue props | defineProps&lt;T&gt; 会用吗？ |\n'
                 '| 泛型 | 写得出 Page&lt;T&gt; 吗？ |\n'
                 '| 边界 | JSON.parse 后有守卫吗？ |\n'
                 '| 工程 | CI 是否跑 vue-tsc？ |\n'),
                ('TIP', None, '练手题',
                 '把题库列表页的 `any` 全部去掉：'
                 'Problem、Page、ApiResponse 三类建齐。'),
            ],
        },
        {
            'slug': 'ts-interview-qa',
            'title': '面试常问',
            'blocks': [
                ('PARAGRAPH', None, None,
                 '面试常问：`any` vs `unknown`、接口 vs 类型别名、'
                 '泛型约束、如何给第三方库补类型、'
                 '为何生产环境仍可能类型躺平（断言、错误建模）。'),
                ('TABLE', None, '提纲',
                 '| 问题 | 要点 |\n'
                 '| --- | --- |\n'
                 '| any / unknown | 放弃检查 vs 强制收窄 |\n'
                 '| interface / type | 合并 vs 联合/映射更强 |\n'
                 '| never | 穷尽检查、不可能的值 |\n'
                 '| 断言 | 边界谨慎用，勿掩盖错误 |\n'
                 '| 严格空值 | 把空指针前移到编译期 |\n'),
                ('TIP', None, '用项目说话',
                 '准备一个「去掉 any 后抓到真实 bug」的故事，'
                 '比背概念更有说服力。'),
            ],
        },
    ],
})

COURSE = {
    'slug': 'typescript-frontend-basics',
    'name': 'TypeScript 前端基础',
    'source_url': 'https://www.typescriptlang.org/docs/handbook/2/everyday-types.html',
    'license': '演示内容·基于 TypeScript Handbook 与 Vue 官方 TS 指南重写·仅供训练',
    'renames': [
        ('类型基础', '类型怎么帮你'),
    ],
    'chapters': CHAPTERS,
}
