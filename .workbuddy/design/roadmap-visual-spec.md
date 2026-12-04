# /path「学习路线总览」视觉规范

> 目标文件：`apps/web/src/views/auth/PathSelectView.vue`（重做后建议改名 `RoadmapView.vue`）
> 令牌来源：`apps/web/src/styles/main.css`，**不新增品牌色、不改 main.css**；本页变量一律用既有权杖或 `color-mix` 派生。
> 配套静态稿：`.workbuddy/design/roadmap-mockup.html`（单文件，右上角可切浅/深色）

---

## 0. 三个前置判断（先看这里，避免返工）

**① 选中态用品牌蓝，琥珀不参与导航。**
当前章节/当前路线一律 `--brand-ink`；`--warn #b8730d` 只保留给「推荐 / 进行中 / 待办」这类**语义**标记，且**只做非文字元素**（4px 圆点、2px 左条、图标）。
理由（有数）：`#b8730d` 在 `#fff` 上 3.82:1、在 `--warn-soft-bg #fff8ea` 上 3.61:1，13px/11px 正文都过不了 AA（4.5）。参考图那种琥珀字我们是**不能照抄**的，抄过来就是无障碍缺陷。导航是「位置」不是「状态」，用品牌色表达位置、用琥珀表达状态，语义不重叠。

**② 正文/标题色必须区分 `--brand` 与 `--brand-ink`。**
浅色 `--brand #1677ff` 在 `#fff` 上只有 **4.10:1**，不能当 13px 文字色；`--brand-ink #0958d9` 是 **6.16:1**。
规则：**文字一律 `--brand-ink`；`--brand` 只用于非文字的条/点/描边**（3:1 够）。深色反过来：`--brand #6b86f5` 有 5.81:1 可用，但为了一套代码两套主题不分支，文字仍写 `--brand-ink #93a8ff`（8.49:1），更稳。

**③ 编号与 11px 微标不许用 `--faint`。**
`--faint #8d94a3` 在浅色底只有 **3.05:1**，main.css 里已注明「仅用于图标与占位符」。目录里的 `1.1 / 3.10` 是**要被读的**编号，用 `--muted`（4.8:1）。参考图的灰编号也不能照抄。

---

## 1. 设计原则

1. **一页两轴，各管一件事**：左栏只管「我在哪」（位置/层级），右栏只管「这条路是什么」（定位/章节/承诺）。左栏不做元信息，右栏不重复折叠。
2. **层级靠字重与颜色，不靠字号**：全站正文 13px，目录一级与二级同为 13px，用 600/400、`--ink`/`--ink2` 区分。34 行目录里出现 4 种字号会立刻变成「色块噪音」。
3. **一种视觉机制只给一种状态**：底色（`--brand-soft`）只属于「当前章节」，字色（`--brand-ink`）只属于「当前路线」。两者不叠加、不互相借用，用户不会把「所在路线」误读成「所在章节」。
4. **长目录靠结构控高，不靠缩字号**：折叠 + 组头粘性 + 容器内滚动，三件事组合后，40 行的目录在 744px 高度里也能用。
5. **动效只有两处**：折叠（`grid-template-rows` 0fr↔1fr）、选中态过渡。全部 160ms `--ease`，不做位移、不做缩放、不做阴影堆叠。

---

## 2. 栅格与尺寸

### 2.1 桌面（≥1200，页面 `max-width: 1200` + `padding: 40px 24px 8px`）

| 区域 | 值 |
|---|---|
| 容器内宽 | 1152px（1200 − 24×2） |
| 左栏宽 | **260px 固定**（`--rail-w`），不随断点收窄 |
| 栏间细线 | 位于 `left: 260px`，1px `--line`，**挂在 `.rm-layout` 的伪元素上**（见 §10.2） |
| 栏间距（gutter） | **28px**（`--rail-gutter`，含右栏的 `padding-left`） |
| 右栏内容宽 | **864px**（1152 − 260 − 28） |
| 左栏右内边距 | 20px（列表与细线之间留白，让 8px 圆角的 hover 底不压线） |
| 章节行内边距 | 20px 左右、14px 上下 |

### 2.2 粘性区高度（全站已定：`--topbar-h: 60px` + `--subnav-h: 48px` = 108px）

```
.rm-rail {
  position: sticky;
  top: calc(var(--topbar-h) + var(--subnav-h) + 24px);   /* = 132px */
  max-height: calc(100vh - var(--topbar-h) - var(--subnav-h) - 48px); /* = 100vh − 156px */
  display: flex; flex-direction: column;
  padding-right: 20px;
}
.rm-rail__head { flex: none; padding: 20px 10px 10px; }   /* 20px 让标签基线贴住右卡 kicker */
.rm-rail__list { overflow-y: auto; overscroll-behavior: contain; }
```

- 132px = 108（两条导航）+ 24（呼吸）。**不要写成 `top: 108px`**，那样栏顶会顶到 subnav 下沿。
- 左栏顶部 20px 内边距是刻意值：右卡 hero 是 24px 顶距，两侧标签因此在同一基线上；两边都写 0 会让「学习路线总览」比卡片首行高 12px，看起来像错位。

### 2.3 行高表

| 元素 | 高 | 说明 |
|---|---|---|
| 目录一级（组头） | 34px | 圆角 8px，`padding: 0 10px` |
| 目录二级（章节） | 30px | 圆角 8px，`padding: 0 10px 0 22px` |
| 组间距 | 8px | `margin-bottom: 2px` + `.rm-group + .rm-group { margin-top: 6px }` |
| 详情 hero | `padding: 24px 20px 18px` | |
| 元信息条 | 每格 `padding: 11px 0 12px 18px` | 上/下 1px `--line` |
| 章节行 | `padding: 14px 20px` | 行间 1px `--line-soft` |
| 确认区 | `padding: 16px 20px 18px` | 上边框 1px `--line` |

### 2.4 间距标尺（本页只用这几档）

`2 / 6 / 8 / 10 / 12 / 14 / 18 / 20 / 24 / 28`。不出现 5px、7px、13px、15px 这类奇数间距。

---

## 3. 字号阶梯（克制，全页只有 7 档）

| # | 角色 | 字号 / 行高 / 字重 / 字距 | 颜色 | 字体 |
|---|---|---|---|---|
| 1 | 页面标题 `h1` | **28** / 1.18 / 700 / −0.9px | `--ink` | sans |
| 2 | 路线标题 `h2` | **22** / 1.30 / 700 / −0.5px | `--ink` | sans |
| 3 | 一句话定位 `.lede` | **13.5** / 1.72 / 400 | `--muted` | sans |
| 4 | 目录一级 / 二级、元信息值、按钮 | **13** / 1.4 / 600 · 400 · 600 | 见 §6 | sans |
| 5 | 章节标题 `h3` | **14** / 1.45 / 600 / −0.15px | `--ink` | sans |
| 6 | 要点 `li`、`去学习`、提示 | **12** / 1.70 / 400 | `--muted` / `--brand-ink` | sans |
| 7 | 编号、kicker、元信息 label、`当前` 徽标 | **11** / 1 / **500（编号，mono）· 400（中文）** / +0.04em | `--muted` | mono（编号）/ sans（label） |

规则：
- **不出现 32px 的 `h1`**（main.css 全局是 32px，本页要在 scoped CSS 里覆盖成 28px，这是本次唯一需要「违抗」全局值的地方，理由：同屏还有 22px 的路线标题，32 会把它压成第三级）。
- **字重只用 400 / 500 / 600 / 700 四个整数位**。`--font-sans` 是 Plus Jakarta Sans（只有 400/500/600/700），中文全部走系统回退字体：450、650 这种中间值会被浏览器取整或合成加粗，中英混排一行里就会粗细不匀。
- **中文的 500 不能依赖**——原因不是「没有 500」，而是**渲染结果依平台而变**：

  | 字符类型 | 字体来源 | `500` 的落地 | `600` 的落地 |
  |---|---|---|---|
  | 拉丁 / 数字 | Plus Jakarta Sans（随包） | **真 500** | 真 600 |
  | 中文 · macOS / iOS | PingFang SC **有 Medium** | **真 500** | 真 600（Semibold） |
  | 中文 · Windows | 微软雅黑只有 Regular/Bold | **取整到 400** | **取整/合成到 700** |

  危害不是「没生效」，而是**同一个 `font-weight: 500`，Mac 上是 Medium、Windows 上是 Regular**：评的人在 Mac 上看得见层次，用户在 Windows 上看到的是平的，评审永远发现不了。所以本页中文**只在 400 / 600 / 700 之间选**：目录序数「一、」和 `去学习` 都用 **400**（强调靠 `--brand-ink` 的颜色，不靠字重），600 只给「需要明显重于正文」的地方。
- **`600` 在只装 400/700 的 Windows 字族上会落到 700，这是全站既有现象**（main.css 到处是 600），**本页不单独处理**：保持和全站一致优先于「本页特别正确」。不要为了「更准」在本页把 600 改成 700——那样 Mac 上会立刻过重，且和全站其它页脱节。
- **500 只给拉丁字符与数字**：`.rm-item .n` 编号、`.rm-meta .num`、`.rm-kicker b`。
- 想表达「比 400 重一点」时，用**颜色或字号**，不要用中间字重——这和 §1 原则 2 是同一件事。
- 13.5px 不是新造：`--page-head .sub` 就是 13.5，复用既有值。
- 数字（12 周 / 8 个 / 1.3 / 01）走 `--font-mono` + `font-variant-numeric: tabular-nums`；中文标题永远不走 mono。

---

## 4. 颜色取值表

> 左栏在 `--bg` 上（不是面板），所以左栏内**不要**用 `--glass-ink2`；右栏在面板里，深色下 `--muted` 已被 main.css 自动改写成 `--glass-ink2`，直接引用 `var(--muted)` 即可，**不要手写颜色**。

| 用途 | 浅色 | 深色 | 对比度 / 备注 |
|---|---|---|---|
| 页面底 | `--bg` `#fbfbfd` | `--bg` `#04060b` + 星场渐变 | 沿用 body 规则 |
| 详情面板底 | `--panel` `#fff` | `--glass-card-bg` `rgba(11,17,27,.76)` + `--glass-blur-card` + `--glass-elev-1` + 顶部 3.5% 白光 | 深色按「卡片档」玻璃 |
| 面板描边 | `--line` `#e8eaf0` | `--glass-hairline` `rgba(255,255,255,.11)` | |
| 栏间细线 | `--line` | `--line`（8% 白） | 挂在容器伪元素 |
| 行内分隔 | `--line-soft` `#f1f3f7` | `--line-soft`（4.5% 白） | 章节行之间 |
| 主文字 | `--ink` `#0d1017` | `--ink` `#eef1f8` | 16.2:1 / 15.3:1 |
| 次文字（目录二级、表单标签） | `--ink2` `#39404e` | `--ink2` `#bcc4d3` | 10.4:1 / 11.1:1 |
| 说明文字（要点、kicker、label、编号） | `--muted` `#6a7180` | 面板内 `--glass-ink2` `#b6becd`；左栏内 `--muted` `#8892a6` | 4.8:1 / 10.3:1 / 6.1:1 |
| 当前章节 文字 | `--brand-ink` `#0958d9` | `--brand-ink` `#93a8ff` | 在 `--brand-soft` 上 **5.50:1** / **7.20:1** |
| 当前章节 底色 | `--brand-soft` `#eef2fe` | `--brand-soft` `rgba(107,134,245,.14)` | 深色合成后约 `#181f37` |
| 当前路线 文字 | `--brand-ink` | `--brand-ink` | 6.16:1 / 8.49:1 |
| 悬停底（目录行） | `--line-soft` | `--line-soft` | |
| 悬停底（章节行） | `--surface-soft` `#f6f7fa` | `--surface-soft` `#111823` | |
| 确认区底 | `--surface-soft` | `--surface-soft` | 面板内的实底（玻璃不可嵌套） |
| 主按钮 | `--solid-bg` `#0d1017` / `--solid-ink` `#fff` | `--solid-bg` `#4e63d8` | hover 用 `--solid-bg-hover` |
| placeholder | `--muted`（覆盖默认 `--faint`） | `--muted` | 4.84:1；唯一填写示例，必须可读 |
| 禁用按钮 | 字 `--muted` / 底 `--surface-soft` | 同 | **4.56:1** / 5.69:1；不要 `--faint` on `--line-soft`（≈2.9:1） |
| 当前章节左条（详情内） | `--brand` `#1677ff`（非文字，3:1 达标） | `--brand` `#6b86f5` | 仅 2px 宽的条 |
| 语义琥珀（推荐/进行中） | `--warn` `#b8730d` **只做点/条/图标** | `--warn` `#d4a017` | 3.82:1 / 8.08:1，**不做文字** |

**深色三项强约束**
1. 面板必须是玻璃卡档（`.76`），不要 `--panel` 实底：深空底上整块 `#0a0f18` 会把星场切成方块。
2. 玻璃卡内不要嵌套第二个玻璃（章节行、确认区一律实底 `--surface-soft`）。
3. 面板内的 `--muted` 靠 main.css 对 `.panel` 的自动改写拿到 `--glass-ink2`；本页容器如果要自绘面板，必须在容器上补这一句：`--muted: var(--glass-ink2);`，否则深色下要点会掉到 4.5 以下。

---

## 5. 目录五态（左栏）

| 状态 | 选择器 | 视觉 |
|---|---|---|
| **默认 · 一级**（路线组） | `.rm-group__head` | 高 34、`--ink`、600；序数「一、」`--muted` **500**；右侧 5px 描边 chevron `--faint`→`--ink2` |
| **默认 · 二级**（章节） | `.rm-item` | 高 30、`--ink2`、**400**；编号 11px mono `--muted`，固定宽 30px；`padding-left: 22px` |
| **悬停** | `:hover` | 底 `--line-soft`，字升到 `--ink`（二级编号升到 `--ink2`）；**不加位移、不加边框、不加阴影** |
| **当前章节** | `.rm-item.is-current` | 底 `--brand-soft`、字 `--brand-ink` 600、编号 `--brand-ink`；圆角 8；`aria-current="true"` |
| **当前路线** | `.rm-group.is-active > .rm-group__head` | **只换字色**：`--ink` → `--brand-ink`（名称 600 保持）；序数与 chevron 不变 |
| **折叠** | `.rm-group.is-collapsed` | chevron 从 `rotate(45deg)` 回 `rotate(-45deg)`；`grid-template-rows: 1fr → 0fr`，160ms |

为什么「当前路线」不画竖条/底色：
- 通栏 2px 竖条会被 8px 圆角的行底切出「**「**」的括号感；
- 18px 短刻度会被读成「– 一、Java…」的破折号；
- 浅底会和「当前章节」的 `--brand-soft` 撞车（父子两行同色块，层级直接糊掉）。
→ 结论：**字色 = 位置，底色 = 章节**，一套机制一种状态。VitePress/Stripe docs 同款解法。

**折叠指示器**直接复刻 main.css 的 `.disclosure` 写法（5px 方框 + 1.6px 右/下描边 + 旋转），不要用 `▸ ▾` 字体符号（不同系统字重不一），也不要用原生 `<details>` 三角。

**两条状态绑定约定（与体验规范对齐，视觉值不变）**
- `.is-active` 的语义是**「正在查看的路线」**，绑定 `currentRoadmapId`，不是「已选择的路线」。理由：视觉上只有五态，加第六态会破「一种机制一种状态」；而「在看 B、已选 A」是常态，左栏必须反映 B。已选/未选只由确认区按钮文案表达（7 态见 §6.1）。
  - **必须补的读屏线索**：`is-active` 只用字色区分，是纯颜色线索。在组头内挂 `<span class="sr-only">（正在查看）</span>`——**用真元素，不用伪元素**（`::before` 的 `content` 在部分读屏/浏览器组合下读不出来）。`.sr-only` 直接复用 main.css 第 612 行那个，不要新写；它不占视觉、不影响 34px 行高。
- 折叠组内的按钮仍留在 Tab 序列里（`grid-template-rows: 0fr` 只改高度，不隐藏可聚焦性）。折叠态必须对 `.rm-group__body` 加 **`inert`**（或动画结束后 `visibility: hidden`），否则键盘用户会 Tab 进看不见的区域。这是折叠态唯一的非视觉补充，动效参数不变。

---

## 6. 详情区结构（右栏，一个 `.panel`，无静置阴影）

```
.rm-detail（panel，radius 12，border 1px --line，overflow: hidden）
├── .rm-hero            24/20/18px
│   ├── .rm-kicker      11px mono 数字「路线 01 / 05 · 全栈方向」--muted
│   ├── h2              22/700  路线名
│   └── .lede           13.5/1.72 --muted，max-width 52em（一句话定位，1~2 行）
├── .rm-meta            grid 4 列，上/下 1px --line；格间 1px --line 竖分隔（同 .kpis 语言）
│   └── 目标岗位 / 建议周期 / 章节数 / 难度：label 11px --muted + value 13px 600 --ink
├── .rm-chapters
│   ├── .rm-ch          章节行：columns 40px | 1fr | 64px，gap 14，padding 14px 20px
│   │   ├── .rm-ch__n   mono 11px --muted（40px 宽，容得下 3.11）
│   │   ├── h3          14/600 --ink
│   │   ├── .rm-points  要点 12/1.7 --muted，圆点 3px，gap 3px
│   │   └── .rm-ch__go  「去学习 →」12px 500 --brand-ink（常显，不做 hover 才出现）
│   └── .rm-ch.is-current  仅加 `inset 2px 0 0 var(--brand)` + 编号转 --brand-ink + 「当前」徽标
│                          不加 --brand-soft 底：底色的语义已归左栏
├── .rm-more            被折叠的余下章节：「还有 N 个章节 ——— 展开全部」12px --muted + .btn.ghost.sm
└── .rm-confirm         border-top 1px --line，底 --surface-soft，radius 下 12
    ├── 目标岗位   .input  flex 1 1 240px
    ├── 准备周期   .input  flex 0 0 128px（mono）
    └── 提示 12px --muted + 主/次按钮（7 态见下表）
```

### 6.1 确认区按钮 7 态（文案由体验规范定稿，视觉只分两类）

| 态 | 条件 | 文案 | 视觉 |
|---|---|---|---|
| L 未登录 | `!token` | 登录后确认 | `.btn` 实底 |
| ML 读取中 | `/auth/me` pending | 读取中… | 实底 + `aria-busy="true"`（可带 `disabled`） |
| N 首次 | `me.learningPathId == null` | 确认这条路线 | `.btn` 实底 |
| C 切换 | 已选 A、当前看 B | 确认并切换路线 | `.btn` 实底 |
| D 改参数 | 已选 A、当前 A、表单 dirty | 保存并更新计划 | `.btn` 实底 |
| **A 已确认未改** | 已选 A、当前 A、!dirty | **去看学习计划** | **`.btn.ghost`** |
| S 提交中 | saving | 保存中… | 实底 + `aria-busy="true"` |

**视觉只需要落两件事**：
1. **实底 = 「要提交」，ghost = 「只是导航」**。A 态用 ghost 是刻意降权——这条路线已经达成，不该继续用最强行动色催。切换路线的入口是「点左栏另一条路线」，**确认区不放第二个切换按钮**。
2. 其余 5 个实底态共用同一套 `.btn`，不新增样式、不新增尺寸。最长文案 6 字（确认并切换路线 / 去看学习计划），`<900` 下 `width: 100%` 也放得下。

- 表单一律用现有 `.field / .input / .btn`，不新造控件样式。三处**必须覆盖**既有默认值：
  - placeholder：main.css 走 `--faint`（浅色 3.05:1），而这里 placeholder 是唯一的填写示例（「例如：Java 后端工程师」），**改 `--muted`**（4.84:1）。选择器 `.input::placeholder { color: var(--muted); opacity: 1 }`。
  - 瞬态按钮（ML / S）：**不是不可用**，不要套 `.btn:disabled` 的灰（`--faint` on `--line-soft` ≈ 2.9:1）。保留 `--solid-bg` 底 + `--solid-ink` 字，加 `aria-busy="true"` + `cursor: progress`；`[aria-busy="true"]` 规则必须写在 `[disabled]` **之后**，否则被灰底覆盖。
  - 真正的 `disabled`（无 busy 的不可点）：底用 `--surface-soft`、字用 `--muted` = **4.56:1**（浅）/ **5.69:1**（深），不要用 `--line-soft` + `--faint`。
- 「去学习」一律链到 **`/learn`**。现有 router 没有 `/learn/:courseSlug` 单段路由（只有 `/learn/:courseSlug/:lessonSlug` 两段），章节深链会 404。
- 「确认」区**不做 sticky**：它是一次性承诺动作，不是常驻工具条；sticky 会和左栏粘性区在滚动时互相抢注意力。
- 章节数 ≤ 8 时全量展开，> 8 时展示前 3~5 + `.rm-more`（Python 那条 11 章会用到）。
- 页面副标题的章节总数（当前 34 = 8+5+11+5+5）**由数据长度渲染**，不要写死常量；左栏目录行数必须与它一致，用户会数。

---

## 7. 响应式

| 断点 | 变化 |
|---|---|
| **≥1200** | 栅格 260 + 28 + 864；`h1 28`；元信息 4 列；章节行 3 列（编号/正文/链接） |
| **1180–900** | 页面 `padding: 36px 20px`；**目录仍是 260**（让位靠 gutter 28→24 与 padding 24→20）；`h1 26`；元信息在 **≤1080 退成 2×2**（4 列会把「Java 后端 / 全栈工程师」挤成省略号）；章节行仍是 3 列 |
| **<900** | 单列。目录变**抽屉**：`position: fixed; inset: calc(topbar+subnav) auto 0 0; width: min(86vw, 320px)`，底 `--bg-elevated`，`--shadow-lg`，`translateX(-105%) → 0`，200ms；`页面头部`出现「目录」按钮（≥901 隐藏）。抽屉内行高：组头 40、章节 38（触屏目标）；组头底改 `--bg-elevated`（否则每条出现一条 `#fbfbfd` 灰带）。章节行退 2 列：编号 + 正文，「去学习」落到正文下方 8px。确认区 `padding: 14px 16px`，按钮行 `width: 100%` |
| **<680** | `h1 23`；`.input` 字号 16px 防 iOS 聚焦缩放（main.css 既有规则，不要覆盖） |

---

## 8. 动效

| 处 | 属性 | 时长 / 曲线 |
|---|---|---|
| 折叠 | `grid-template-rows: 1fr ↔ 0fr`（内层 `overflow: hidden`） | 160ms `--ease` |
| chevron | `transform: rotate(-45deg) ↔ 45deg` | 160ms `--ease` |
| 悬停 / 当前态 | `background-color`、`color` | 160ms `--ease` |
| 抽屉 | `transform: translateX` | 200ms `--ease`（与 `.sidebar` 一致） |

- 不写 `transition: all`。
- 折叠区域要加 `@media (prefers-reduced-motion: reduce) { transition: none }`。
- 目录滚动用 `scrollIntoView({ block: 'nearest' })`，**不要 `behavior:'smooth'`**（会和折叠动画叠加，看起来像卡顿）。

---

## 9. 无障碍

- 组头：`<button aria-expanded>`；章节：`<button aria-current="true">`。
- 焦点环沿用全局 `:focus-visible`（2px `--brand`）；深色下 main.css 已把面板内改 `--brand-ink`。
- 目录 `role="navigation"` + `aria-label="学习路线总览"`。
- **当前路线是纯颜色线索**（只换字色），要在 `is-active` 组头内补 `<span class="sr-only">（正在查看）</span>`，复用 main.css:612 的 `.sr-only`。
- 折叠组：`inert`（详见 §5）。**不可用 `visibility: hidden` 直接切**——它会让折叠动画期间内容突然消失，只能作为动画结束后的兜底。
- 抽屉：`aria-controls` + `aria-expanded`；`Esc` 关闭、点条目关闭、**点遮罩关闭**。触屏没有 Esc，**遮罩是必需件不是可选项**（CourseCenter 缺遮罩是那一页的遗留缺陷，不作为基准）。z-index 比抽屉低一层。

  ```css
  .rm-scrim { background: color-mix(in srgb, var(--ink) 62%, transparent); }
  html[data-theme="dark"] .rm-scrim { background: rgba(0, 0, 0, 0.62); }
  ```

  **必须用 `--ink`，不能用 `--bg`**（这条改过一次）：浅色 `--bg #fbfbfd` 62% 叠在同为近白的页面上是 **251→251**，亮度一点没降，视觉结果是「发雾」而不是「变暗」。`--ink` 遮罩只压面板（`#fff`→`#676767`），正文因此掉到 3.46:1 进「不可读档」，而 `#fff` 抽屉仍是画面最亮块 → 不抢戏。深色写显式黑是**等价替换**（`--bg 62%` 与 `rgba(0,0,0,.62)` 都把正文压到 ≈`#5a5d61`），只为一件事：将来有人调 `--bg`，遮罩不会跟着一起坏——`--bg` 同时当「页面底」和「压暗层」是这次埋的雷。

  **验遮罩必须同时看两个维度**，只看一个会得出相反结论：
  | 透明度 | 面板 | 遮罩上正文对比 | 判断 |
  |---|---|---|---|
  | 32%（Material） | `#adadad` | 8.5:1 | 正文照样能读 → 不够 |
  | 50%（Bootstrap offcanvas） | `#848484` | 5.2:1 | 仍过 AA → 不够 |
  | **62%** | `#676767` | **3.46:1** | 「正文不可读 + 抽屉仍最亮」的最小档 |

  ① 面板亮度差（是否真的变暗）；② 遮罩上正文对比（是否已不可读）。只看 ② 会判「正文对比正常、成立」，而实际面板亮度没降——浅色那次就是这么错的。

---

## 10. 实现时最容易做错的 5 个点

1. **把 `--brand` 当文字色用**。`#1677ff` 在白底 4.10:1，13px 正文直接不合格。所有文字色写 `--brand-ink`，`--brand` 只留给条/点/描边。深色也不要图省事写 `--brand`（虽然 5.81 能过），两套主题一个值才能保证「改一处不裂」。
2. **栏间细线挂在 `sticky` 的左栏上**。左栏是 `position: sticky` 且高度随内容（约 560px），`border-right` 会停在目录最后一行下方 200px 处悬空。正确做法：细线挂 `.rm-layout::before { position:absolute; top:0; bottom:0; left: 260px }`，随容器满高。
3. **折叠用 `max-height` 硬设**。`max-height: 600px` 的过渡在 8 章和 11 章之间速度不一致，且折叠后仍占位。用 `display:grid; grid-template-rows: 1fr → 0fr` + 内层 `overflow:hidden; min-height:0`（少了 `min-height:0` 高度不会归零，这是最常见的半截失败）。
4. **深色玻璃卡里的 `--muted` 忘了改写**。手写 `--panel` 或自绘容器时，深色下面板不触发 main.css 的 `.panel` 规则，要点文字会掉到 4.5:1 以下；要么容器类名带上 `.panel`，要么显式写 `html[data-theme="dark"] .rm-detail { --muted: var(--glass-ink2) }`。
5. **组头粘性 + 抽屉底色打架**。`--rail-head-bg` 用 `var(--bg)` 在浅色下是对的（栏在 `#fbfbfd` 上），但 <900 抽屉底是 `--bg-elevated #fff`，粘性组头会露出五条灰带。必须给 `.rm-rail .rm-group__head` 单写一条 `background: var(--bg-elevated)`。
6. （附加，容易忘）**编号列宽写成 26px**。`3.10 / 3.11` 是四位，`JetBrains Mono` 11px 下单字符 6.6px，26px 装不下，编号会溢出压到标题上。列宽取 **30px**（本稿实测值），并且 `flex: none`。
7. （附加）**把章节总数写成常量**。当前是 **34**（8+5+11+5+5），副标题里的数字与 `rm-meta` 的「章节数」都应由数据渲染；写死 33 会和左栏 34 行对不上——用户会数。

---

## 11. 验收清单

- [ ] 浅/深两套下发一条 route 切换，左栏「学习路线总览」与右卡 kicker 同基线
- [ ] 34 行目录全展开时，容器内滚动、组头粘性、无横向溢出
- [ ] 折叠任一组后，总高度回落，无 2px 残高
- [ ] 当前章节底色 + 当前路线字色同时可见且不互相干扰
- [ ] 深度滚动后左栏仍完整可见，栏间细线不断头
- [ ] **字重在 Windows 上过一眼**（或在 DevTools 把 `font-family` 临时砍到只剩 `Microsoft YaHei`）：只在 Mac 上评字重，等于只测了约 40% 的用户——Mac 有 PingFang Medium，Windows 会把 500 折成 400、600 折成 700。本稿所有截图是在 **Windows / Edge** 下出的，看到的是 Windows 那条路径（600 偏重），macOS 上会更轻一档，属预期，不要为了匹配截图去改字重。
- [ ] 900px / 1180px / 1441px 三个宽度无横向滚动条（`scrollWidth === clientWidth`）
- [ ] 页面内所有正文/11px 微标在浅色下 ≥4.5:1（用 `--muted` 及以上，不用 `--faint`）
