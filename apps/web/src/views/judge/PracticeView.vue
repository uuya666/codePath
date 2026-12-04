<template>
  <div class="page page--wide">
    <JudgeTabs />

    <header class="page-head">
      <div>
        <h1>练习沙箱</h1>
      </div>
      <div class="page-actions">
        <button class="btn ghost" type="button" @click="openPlugins">插件</button>
        <RouterLink class="btn ghost" to="/problems">去题库</RouterLink>
      </div>
    </header>

    <p v-if="!languageOptions.length" class="notice notice--err sandbox-empty">
      <span>还没有启用任何语言包。</span>
      <button class="btn ghost sm" type="button" @click="openPlugins">去设置启用</button>
    </p>

    <section v-else class="sandbox panel panel--solid">
      <div class="runbar">
        <AppSelect
          v-model="language"
          class="lang"
          :options="languageOptions"
          aria-label="编程语言"
          @change="onLanguageChange"
        />
        <button class="btn ghost" type="button" @click="resetTemplate">重置模板</button>
        <button
          v-if="plugins.isEnabled('tool-format')"
          class="btn ghost"
          type="button"
          @click="formatCode"
        >格式化</button>
        <div v-if="plugins.isEnabled('tool-snippets') && snippets.length" class="snip">
          <AppSelect
            v-model="snippetId"
            :options="snippetOptions"
            aria-label="插入代码片段"
          />
          <button class="btn ghost" type="button" :disabled="!snippetId" @click="insertSnippet">插入片段</button>
        </div>
        <input
          v-model="stdin"
          class="stdin-inline"
          type="text"
          placeholder="stdin（可选）"
          aria-label="标准输入"
        />
        <span v-if="!canRunCurrent" class="run-hint">当前语言仅支持编辑预览</span>
        <button class="btn ghost" type="button" @click="openOutputWindow">输出窗口</button>
        <button
          class="btn submit"
          type="button"
          :disabled="running || !code.trim() || !canRunCurrent"
          :title="canRunCurrent ? 'Ctrl/⌘ + Enter' : undefined"
          @click="run"
        >
          {{ running ? '运行中…' : '运行' }}
          <kbd v-if="canRunCurrent && !running" class="run-kbd" aria-hidden="true">
            <span class="run-kbd__key">{{ modKey }}</span>
            <span class="run-kbd__key">
              <svg viewBox="0 0 16 16" width="10" height="10" fill="none" stroke="currentColor" stroke-width="1.7" stroke-linecap="round" stroke-linejoin="round">
                <path d="M13.2 3.1v4.3a2 2 0 0 1-2 2H3.6" />
                <path d="M6.4 6.5 3.4 9.4l3 2.9" />
              </svg>
            </span>
          </kbd>
        </button>
      </div>

      <div
        ref="workspaceEl"
        class="workspace"
        :class="{ 'is-splitting': splitting }"
        :style="{ '--editor-pct': editorPct }"
      >
        <aside class="problem-pane" aria-label="题目">
          <header class="pp-head">
            <span class="pp-title">题目</span>
            <div class="pp-actions">
              <button v-if="problem && !pickerOpen" class="pp-link" type="button" @click="openPicker">换题</button>
              <button v-if="problem && !pickerOpen" class="pp-link" type="button" @click="clearProblem">移除</button>
              <button v-if="pickerOpen && problem" class="pp-link" type="button" @click="closePicker">取消</button>
            </div>
          </header>

          <div class="pp-body">
            <!-- 从题库 / 本地导入 -->
            <div v-if="pickerOpen" class="pp-picker">
              <div class="pp-tabs" role="tablist" aria-label="导入来源">
                <button
                  type="button"
                  class="pp-tab"
                  role="tab"
                  :aria-selected="pickerSource === 'bank'"
                  :class="{ on: pickerSource === 'bank' }"
                  @click="pickerSource = 'bank'"
                >题库</button>
                <button
                  type="button"
                  class="pp-tab"
                  role="tab"
                  :aria-selected="pickerSource === 'local'"
                  :class="{ on: pickerSource === 'local' }"
                  @click="pickerSource = 'local'"
                >本地</button>
              </div>

              <template v-if="pickerSource === 'bank'">
                <input
                  v-model="problemQuery"
                  class="pp-search"
                  type="search"
                  placeholder="搜索题目标题…"
                  aria-label="搜索题目"
                />
                <p v-if="problemListLoading" class="pp-hint">加载中…</p>
                <p v-else-if="problemListError" class="pp-hint pp-hint--err">{{ problemListError }}</p>
                <p v-else-if="!filteredProblems.length" class="pp-hint">没有匹配的题目</p>
                <ul v-else class="pp-list">
                  <li v-for="p in filteredProblems" :key="p.id">
                    <button class="pp-item" type="button" @click="loadProblem(p.slug)">
                      <span class="pp-item__title">{{ p.title }}</span>
                      <span class="pp-diff" :data-diff="p.difficulty">{{ diffLabel(p.difficulty) }}</span>
                    </button>
                  </li>
                </ul>
              </template>

              <div v-else class="pp-local">
                <label class="pp-local__field">
                  <span>标题</span>
                  <input v-model="localDraft.title" class="pp-search" maxlength="120" placeholder="本地题目标题" />
                </label>
                <label class="pp-local__field">
                  <span>题面（Markdown）</span>
                  <textarea
                    v-model="localDraft.descriptionMd"
                    class="pp-local__ta"
                    rows="8"
                    placeholder="粘贴题面，或选择本地 .md / .txt 文件"
                  />
                </label>
                <div class="pp-local__row">
                  <label class="pp-file">
                    <input type="file" accept=".md,.txt,text/plain,text/markdown" @change="onLocalFile" />
                    选择文件
                  </label>
                  <button class="btn sm" type="button" :disabled="!canImportLocal" @click="importLocalProblem">
                    导入本地题
                  </button>
                </div>
                <p v-if="localImportError" class="pp-hint pp-hint--err">{{ localImportError }}</p>
              </div>
            </div>

            <template v-else-if="problem">
              <h2 class="pp-name">{{ problem.title }}</h2>
              <div class="pp-meta">
                <span class="pp-diff" :data-diff="problem.difficulty">{{ diffLabel(problem.difficulty) }}</span>
                <span v-if="problem.timeLimitMs" class="pp-limit">{{ problem.timeLimitMs }} ms</span>
                <span v-if="problem.memoryLimitMb" class="pp-limit">{{ problem.memoryLimitMb }} MB</span>
              </div>
              <p v-if="problemLoading" class="pp-hint">题面加载中…</p>
              <div v-else class="pp-desc" v-html="problemHtml" />
              <div v-if="problem.hintMd || problem.solutionMd" class="pp-help">
                <details v-if="problem.hintMd" class="pp-help__box">
                  <summary>
                    <span class="hp-ic" aria-hidden="true">
                      <svg viewBox="0 0 24 24" width="14" height="14" fill="none" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round">
                        <path d="M9 18h6" /><path d="M10 22h4" />
                        <path d="M12 2a7 7 0 0 0-4 12.7c.6.5 1 1.2 1 2V17h6v-.3c0-.8.4-1.5 1-2A7 7 0 0 0 12 2Z" />
                      </svg>
                    </span>
                    <span>提示 · 仅思路不给代码</span>
                    <span class="hp-chev" aria-hidden="true">
                      <svg viewBox="0 0 24 24" width="12" height="12" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
                        <path d="m9 6 6 6-6 6" />
                      </svg>
                    </span>
                  </summary>
                  <div class="pp-desc" v-html="renderProblemMd(problem.hintMd)" />
                </details>
                <details v-if="problem.solutionMd" class="pp-help__box">
                  <summary>
                    <span class="hp-ic" aria-hidden="true">
                      <svg viewBox="0 0 24 24" width="14" height="14" fill="none" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round">
                        <path d="m7 8-4 4 4 4" /><path d="m17 8 4 4-4 4" /><path d="M14 5l-4 14" />
                      </svg>
                    </span>
                    <span>参考答案 · 完整代码</span>
                    <span class="hp-chev" aria-hidden="true">
                      <svg viewBox="0 0 24 24" width="12" height="12" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
                        <path d="m9 6 6 6-6 6" />
                      </svg>
                    </span>
                  </summary>
                  <p v-if="!solutionHasLang" class="pp-note">参考答案暂未提供 {{ languageChipLabel }} 版本，下面是已提供的语言。</p>
                  <div class="pp-desc">
                    <div v-if="solutionIntroHtml" v-html="solutionIntroHtml" />
                    <span v-if="solutionCur" class="cp-cur-lang">当前语言 · {{ languageChipLabel }}</span>
                    <div v-html="solutionHtml" />
                  </div>
                </details>
              </div>
              <div v-if="problem.samples?.length" class="pp-samples">
                <div v-for="(s, i) in problem.samples" :key="i" class="pp-sample">
                  <span class="pp-sample__label">样例 {{ i + 1 }}</span>
                  <div class="pp-sample__row">
                    <span class="pp-sample__key">输入</span>
                    <pre class="pp-sample__val">{{ prettyText(s.input) }}</pre>
                  </div>
                  <div class="pp-sample__row">
                    <span class="pp-sample__key">输出</span>
                    <pre class="pp-sample__val">{{ prettyText(s.output) }}</pre>
                  </div>
                </div>
              </div>
              <p v-if="problemError" class="pp-hint pp-hint--err">{{ problemError }}</p>
            </template>

            <div v-else class="pp-empty">
              <span class="pp-empty__mark" aria-hidden="true">
                <AppIcon name="notebook" :size="20" />
              </span>
              <p class="pp-empty__text">导入一道题目，提问时会连同题面一起交给 AI</p>
              <button class="btn sm" type="button" @click="openPicker">导入题目</button>
              <p v-if="problemError" class="pp-hint pp-hint--err">{{ problemError }}</p>
            </div>
          </div>
        </aside>

        <div class="editor-pane">
          <header class="code-head">
            <span class="code-title">代码</span>
            <span class="code-lang">{{ languageChipLabel }}</span>
          </header>
          <div ref="editorEl" class="monaco-host" />
        </div>
        <div
          class="pane-split"
          role="separator"
          aria-orientation="vertical"
          aria-label="拖动调整代码区与对话区宽度，双击恢复默认"
          :aria-valuenow="editorPct"
          :aria-valuemin="SPLIT_MIN"
          :aria-valuemax="SPLIT_MAX"
          tabindex="0"
          @pointerdown="onSplitStart"
          @pointermove="onSplitMove"
          @pointerup="onSplitEnd"
          @pointercancel="onSplitEnd"
          @dblclick="onSplitReset"
          @keydown="onSplitKeydown"
        ></div>
        <aside class="io-pane">
          <div class="io-block chat-block">
            <header class="chat-head">
              <span class="chat-title">AI 对话</span>
              <div class="chat-acts">
                <button
                  ref="historyBtnEl"
                  class="chat-tool"
                  :class="{ 'is-open': historyOpen }"
                  type="button"
                  title="历史会话"
                  aria-label="历史会话"
                  aria-haspopup="listbox"
                  :aria-expanded="historyOpen"
                  @click="toggleHistory"
                >
                  <AppIcon name="history" :size="15" :stroke="1.7" />
                </button>
                <button
                  class="chat-tool"
                  type="button"
                  title="删除当前会话"
                  aria-label="删除当前会话"
                  :aria-disabled="activeSession ? undefined : 'true'"
                  @click="deleteActiveSession"
                >
                  <AppIcon name="trash" :size="15" :stroke="1.7" />
                </button>
                <span class="chat-sep" aria-hidden="true"></span>
                <button
                  class="chat-tool"
                  type="button"
                  title="新建会话"
                  aria-label="新建会话"
                  @click="startNewSession"
                >
                  <AppIcon name="plus" :size="15" :stroke="1.7" />
                </button>
              </div>
            </header>

            <div ref="chatListEl" class="chat-list" :class="{ 'is-empty': !chat.length }">
              <p v-if="activeSession && activeSession.dropped > 0" class="chat-dropped">
                已省略较早的 {{ activeSession.dropped }} 条消息
              </p>
              <div v-if="!chat.length" class="chat-empty">
                <span class="chat-empty__mark" aria-hidden="true">
                  <AppIcon name="star6" :size="24" :stroke="1.5" />
                </span>
                <p class="chat-empty__text">
                  <template v-if="auth.token">
                    问代码问题、报错原因或改写建议
                    <button
                      v-if="!aiUsable"
                      type="button"
                      class="linkish chat-setup"
                      @click="openModelSettings"
                    >配置模型</button>
                  </template>
                  <template v-else>
                    <RouterLink :to="{ path: '/login', query: { redirect: '/practice' } }">登录</RouterLink>
                    后可向 AI 提问
                  </template>
                </p>
              </div>
              <div
                v-for="(m, i) in chat"
                :key="i"
                class="chat-bubble"
                :class="m.role === 'user' ? 'is-user' : 'is-ai'"
              >
                <p>{{ m.text }}</p>
                <span v-if="m.template" class="chat-tag">模板降级</span>
              </div>
              <div v-if="asking && askingSessionId === activeId" class="chat-bubble is-ai is-pending">思考中…</div>
            </div>

            <!-- 撤销条留在文档流里：绝对定位会盖住输入卡，删除后反而点不到发送。
                 浮层打开时它被浮层压住，所以那份挂到浮层里（同一份状态，两处挂载）。 -->
            <div
              v-if="undoState"
              class="chat-undo"
              :class="{ 'is-behind': historyOpen }"
            >
              <span class="chat-undo__text">{{ undoLabel }}</span>
              <button
                class="chat-undo__btn"
                type="button"
                title="撤销（Ctrl+Z）"
                @click="undoDelete"
              >撤销</button>
              <span
                class="chat-undo__track"
                aria-hidden="true"
                :style="{ animationDelay: `-${undoElapsedMs()}ms` }"
              ></span>
            </div>

            <div class="chat-composer">
              <div class="chat-ctx">
                <span v-if="problem" class="ctx-chip ctx-chip--problem" :title="problem.title">
                  <AppIcon name="notebook" :size="12" />
                  {{ problem.title }}
                </span>
                <span class="ctx-chip">
                  <AppIcon name="code" :size="12" />
                  {{ languageChipLabel }}
                </span>
                <span v-if="stdin.trim()" class="ctx-chip">
                  <AppIcon name="terminal" :size="12" />
                  stdin
                </span>
                <span v-if="result" class="ctx-chip">
                  <AppIcon name="terminal" :size="12" />
                  输出 · {{ result.verdict }}
                </span>
              </div>
              <textarea
                ref="chatInputEl"
                v-model="chatInput"
                rows="1"
                placeholder="问代码问题、报错原因或改写建议…"
                title="Enter 发送，Shift + Enter 换行"
                @keydown="onChatKeydown"
              />
              <div class="chat-bar">
                <button
                  v-if="result && auth.token"
                  class="chat-tool-text"
                  type="button"
                  :disabled="asking"
                  @click="askAboutOutput"
                >
                  <AppIcon name="sparkle" :size="13" />
                  <span>解释输出</span>
                </button>
                <span v-else-if="!auth.token" class="chat-tip">登录后可提问</span>
                <span v-else class="chat-tip">
                  {{ asking && askingSessionId !== activeId ? '上一条还在回答' : 'Enter 发送' }}
                </span>
                <div v-if="auth.token" class="chat-model-wrap" ref="modelMenuWrap">
                  <button
                    class="chat-model"
                    type="button"
                    :data-ok="aiUsable ? '1' : '0'"
                    :title="aiUsable ? '切换模型 / 打开设置' : '未接入可用模型，点击配置'"
                    :aria-expanded="modelMenuOpen"
                    @click="toggleModelMenu"
                  >
                    <ProviderMark v-if="aiProvider" :id="aiProvider" :name="aiModelLabel" :size="13" />
                    <span class="chat-model__label">{{ aiModelLabel }}</span>
                    <AppIcon name="chevron-down" :size="12" />
                  </button>
                  <div v-if="modelMenuOpen" class="chat-model-menu" role="menu">
                    <button
                      v-for="p in settings.profiles"
                      :key="p.id"
                      type="button"
                      class="chat-model-opt"
                      role="menuitem"
                      :class="{ on: settings.ai?.model === p.model && settings.ai?.baseUrl === p.baseUrl }"
                      :disabled="settings.saving"
                      @click="switchToProfile(p)"
                    >
                      <ProviderMark :id="p.providerId" :name="p.name" :size="13" />
                      <span>{{ p.name }}</span>
                    </button>
                    <p v-if="!settings.profiles.length" class="chat-model-empty">还没有已配置模型，先去设置保存一个</p>
                    <button type="button" class="chat-model-opt chat-model-opt--settings" role="menuitem" @click="openModelSettings">
                      <AppIcon name="settings" :size="13" />
                      <span>打开模型设置</span>
                    </button>
                  </div>
                </div>
                <button
                  class="chat-send"
                  type="button"
                  :class="{ 'is-busy': asking }"
                  aria-label="发送"
                  :disabled="asking || !chatInput.trim() || !auth.token"
                  :title="auth.token ? '发送（Enter）' : '请先登录'"
                  @click="askAi()"
                >
                  <AppIcon name="send" :size="16" />
                </button>
              </div>
            </div>
            <p v-if="storageDead" class="chat-warn" aria-live="polite">本地存储写入失败，本次对话只保留在当前页面</p>
            <p v-if="chatError" class="chat-err">{{ chatError }}</p>
            <!-- 常驻播报：live region 必须先在 DOM 里，内容变化才会被读出来，
                 所以它不能和撤销条一起 v-if，也不能用 .sr-only 之外的方式隐藏 -->
            <span class="sr-only" role="status">{{ undoAnnounce }}</span>
          </div>
        </aside>
      </div>
    </section>

    <Teleport to="body">
      <section
        v-if="outputOpen"
        class="out-win"
        :class="{ 'is-dragging': outDragging, 'is-resizing': outResizing }"
        :style="outWinStyle"
        role="dialog"
        aria-label="运行输出"
      >
        <header class="out-win__head" @pointerdown="onOutDragStart">
          <div class="out-win__title">
            <span>输出</span>
            <span v-if="result" class="verdict" :data-v="result.verdict">{{ result.verdict }}</span>
            <span v-else-if="running" class="out-win__busy">运行中…</span>
          </div>
          <div class="out-win__actions">
            <button
              v-if="result && auth.token"
              class="out-win__clear"
              type="button"
              :disabled="asking"
              @pointerdown.stop
              @click="askAboutOutput"
            >解释</button>
            <button
              v-if="result"
              class="out-win__clear"
              type="button"
              @pointerdown.stop
              @click="copyOutput"
            >{{ copyHint || '复制' }}</button>
            <button
              v-if="result"
              class="out-win__clear"
              type="button"
              @pointerdown.stop
              @click="clearOutput"
            >清空</button>
            <button class="out-win__close" type="button" aria-label="关闭输出窗口" @pointerdown.stop @click="outputOpen = false">
              <AppIcon name="close" :size="14" />
            </button>
          </div>
        </header>
        <pre class="out-win__body" :class="{ err: isErrorVerdict }">{{ outputText }}</pre>
        <div
          v-for="edge in outEdges"
          :key="edge"
          class="out-edge"
          :class="`out-edge--${edge}`"
          aria-hidden="true"
          @pointerdown="onOutResizeStart(edge, $event)"
        />
      </section>
    </Teleport>

    <!-- 历史浮层 teleport 到 body：.sandbox 是 overflow:hidden，留在栏内会被裁掉。
         它带 Tab 陷阱、非模态，所以是 dialog 而不是 listbox：
         listbox 的可访问性约定是 Tab 离开容器、焦点在 option 之间移动，
         而这里每行有两个真按钮、实际落焦的是内部 button，标成 listbox 只会造成「选项+按钮」双重播报。 -->
    <Teleport to="body">
      <div
        v-if="historyOpen"
        ref="historyPanelEl"
        class="chat-hist"
        :style="historyStyle"
        role="dialog"
        aria-label="历史会话"
        tabindex="-1"
        @keydown="onHistoryKeydown"
      >
        <!-- 只有这段滚动：撤销条与 footer 是外壳的固定子元素，
             用 sticky 会被滚到面板底边、盖住「全部清空」 -->
        <div class="chat-hist__scroll">
          <template v-for="group in historyGroups" :key="group.key">
            <p
              v-if="historyGroups.length > 1"
              class="chat-hist__group"
              role="heading"
              aria-level="3"
            >{{ group.label }}</p>
            <div class="chat-hist__list">
              <!-- 行容器只负责定位与悬停，两个真按钮各管各的：button 里不能再嵌 button -->
              <div
                v-for="s in group.items"
                :key="s.id"
                class="chat-hist__item"
                :class="{ 'is-active': s.id === activeId }"
                :data-sid="s.id"
                @mouseenter="historyActive = s.id"
              >
                <button
                  class="chat-hist__main"
                  type="button"
                  :aria-current="s.id === activeId ? 'true' : undefined"
                  @click="switchSession(s.id)"
                >
                  <span class="chat-hist__title">{{ s.title }}</span>
                  <span class="chat-hist__meta">
                    <span v-if="askingSessionId === s.id" class="chat-hist__dot" aria-hidden="true"></span>
                    {{ s.messages.length }} 条 · {{ timeAgo(s.updatedAt) }}
                  </span>
                </button>
                <button
                  class="chat-hist__del"
                  type="button"
                  :title="`删除「${s.title}」`"
                  :aria-label="`删除「${s.title}」`"
                  @click.stop="deleteSession(s.id)"
                >
                  <AppIcon name="close" :size="13" />
                </button>
              </div>
            </div>
          </template>
          <p v-if="!historyGroups.length" class="chat-hist__empty">还没有历史会话</p>
        </div>

        <!-- 浮层会压住聊天区那条撤销条，所以这里再挂一份（同一份状态，不是第二个撤销） -->
        <div v-if="undoState" class="chat-undo is-in-flyout">
          <span class="chat-undo__text">{{ undoLabel }}</span>
          <button class="chat-undo__btn" type="button" title="撤销（Ctrl+Z）" @click="undoDelete">撤销</button>
          <span
            class="chat-undo__track"
            aria-hidden="true"
            :style="{ animationDelay: `-${undoElapsedMs()}ms` }"
          ></span>
        </div>

        <div v-if="sessions.length >= 2" class="chat-hist__foot">
          <button class="chat-hist__clear" type="button" @click="clearAllSessions">全部清空</button>
        </div>
        <p class="chat-hist__hint">最多保留 {{ SESSION_MAX }} 个会话</p>
      </div>
    </Teleport>
  </div>
</template>

<script setup lang="ts">
import { computed, nextTick, onMounted, onUnmounted, ref, watch } from 'vue'
import { storeToRefs } from 'pinia'
import type * as Monaco from 'monaco-editor'
import AppIcon from '../../components/AppIcon.vue'
import AppSelect from '../../components/AppSelect.vue'
import ProviderMark from '../../components/ProviderMark.vue'
import JudgeTabs from '../../components/judge/JudgeTabs.vue'
import { RouterLink } from 'vue-router'
import { http } from '../../api/http'
import { normalizeBreaks, renderProblemMd } from '../../utils/problemMd'
import { splitSolution } from '../../utils/solution'
import {
  GLASS_THEME,
  formatByLanguage,
  languageSnippets,
  languageTemplate,
  monacoLanguageId,
  registerGlassThemes,
} from '../../lib/editorPlugins'
import { useAuthStore } from '../../stores/auth'
import { usePluginsStore } from '../../stores/plugins'
import { useSettingsStore, type AiModelProfile } from '../../stores/settings'
import { useThemeStore } from '../../stores/theme'

type PracticeResult = {
  verdict: string
  stdout?: string
  message?: string
  timeMs?: number
  sandbox?: string
}

type DraftBag = { code: string; stdin: string; dirty?: boolean }

const LANG_KEY = 'codepath.practice.language'
const DRAFT_KEY = 'codepath.practice.drafts.v1'
const OUT_GEO_KEY = 'codepath.practice.outwin.v1'
/** 多会话库。旧版的单数组键 CHAT_KEY 只作为迁移来源读一次，不再写入 */
const SESSIONS_KEY = 'codepath.practice.sessions.v1'
const CHAT_KEY = 'codepath.practice.chat.v1'
const SPLIT_KEY = 'codepath.practice.split.v1'
const LAST_RUN_KEY = 'codepath.practice.lastrun.v1'
const CHAT_MAX = 40
const SESSION_MAX = 20
/** 运行快捷键的修饰键按平台显示：mac 用 ⌘，其余用 Ctrl */
const IS_MAC = /Mac|iPhone|iPad|iPod/i.test(navigator.platform || navigator.userAgent)
const modKey = IS_MAC ? '⌘' : 'Ctrl'
const auth = useAuthStore()
const plugins = usePluginsStore()
const settings = useSettingsStore()
const { isDark } = storeToRefs(useThemeStore())
function monacoTheme() {
  return isDark.value ? GLASS_THEME.dark : GLASS_THEME.light
}

const aiUsable = computed(() => !!settings.ai?.usable)
const aiModelLabel = computed(() => {
  if (!auth.token) return ''
  if (!settings.ai) return '模型…'
  if (settings.ai.usable && settings.ai.model) return settings.ai.model
  if (settings.ai.model) return `${settings.ai.model} · 模板`
  return '模板降级'
})
/** 供应商标志：后端只回 baseUrl，按域名反推，认不出就交给 ProviderMark 兜底 */
const aiProvider = computed(() => {
  const base = (settings.ai?.baseUrl || '').toLowerCase()
  if (base.includes('deepseek')) return 'deepseek'
  if (base.includes('siliconflow') || base.includes('siliconcloud')) return 'siliconflow'
  if (base.includes('openai')) return 'openai'
  if (base.includes('ollama') || base.includes(':11434')) return 'ollama'
  return ''
})

const language = ref((() => {
  try {
    return localStorage.getItem(LANG_KEY) || 'python'
  } catch {
    return 'python'
  }
})())
let lastLang = language.value

const languageOptions = computed(() =>
  plugins.enabledLanguages.map((p) => ({
    value: p.language!,
    label: p.runnable ? `${p.name} · 沙箱` : `${p.name} · 仅编辑`,
  })),
)
/** 上下文标签里只显示语言名，不带「· 沙箱」后缀 */
const languageChipLabel = computed(() => {
  const hit = languageOptions.value.find((o) => o.value === language.value)
  return (hit?.label || language.value).split(' · ')[0]
})

const canRunCurrent = computed(() =>
  plugins.runnableLanguages.some((p) => p.language === language.value),
)

/* 参考答案只渲染当前沙箱语言那一份（题目页浮窗用同一套 utils/solution.ts） */
const solution = computed(() => splitSolution(problem.value?.solutionMd || ''))
const solutionCur = computed(() => solution.value.parts.find((p) => p.lang === language.value) || null)
const solutionParts = computed(() => (solutionCur.value ? [solutionCur.value] : solution.value.parts))
const solutionHasLang = computed(() => !!solutionCur.value)
const solutionIntroHtml = computed(() => renderProblemMd(solution.value.intro))
const solutionHtml = computed(() => solutionParts.value.map((p) => renderProblemMd(p.md)).join(''))

function loadDrafts(): Record<string, DraftBag> {
  try {
    const raw = localStorage.getItem(DRAFT_KEY)
    if (!raw) return {}
    const parsed = JSON.parse(raw)
    return parsed && typeof parsed === 'object' ? parsed : {}
  } catch {
    return {}
  }
}

function saveDraft(lang: string, next: DraftBag) {
  try {
    const all = loadDrafts()
    all[lang] = {
      code: next.code.slice(0, 120_000),
      stdin: next.stdin.slice(0, 20_000),
      dirty: !!next.dirty,
    }
    localStorage.setItem(DRAFT_KEY, JSON.stringify(all))
  } catch {
    /* ignore quota / private mode */
  }
}

function restoreDraft(lang: string): DraftBag | null {
  const d = loadDrafts()[lang]
  if (!d || typeof d.code !== 'string') return null
  return {
    code: d.code,
    stdin: typeof d.stdin === 'string' ? d.stdin : '',
    dirty: !!d.dirty,
  }
}

type ChatMsg = { role: 'user' | 'ai'; text: string; template?: boolean }

type Session = {
  id: string
  /** 首条提问生成后固定，不随后续消息变化 */
  title: string
  createdAt: number
  updatedAt: number
  /** 最多 CHAT_MAX 条，超出从头截断 */
  messages: ChatMsg[]
  /** 被截断丢弃的条数，用来在聊天区顶部提示「已省略较早的 N 条」 */
  dropped: number
}

type StoreV1 = { v: 1; activeId: string | null; sessions: Session[] }

/** 配额写满 / 隐私模式下 localStorage 会抛错：内存里照常用，只是不再落盘 */
const storageDead = ref(false)
/** 本标签页删掉的会话 id。写回时靠它自证清白，否则会从别的标签页的数据里「复活」 */
const removedIds = new Set<string>()

function newSessionId() {
  return `s_${Date.now().toString(36)}_${Math.random().toString(36).slice(2, 6)}`
}

/** 提问压成标题：空白压平、只取 14 个 code point，超出补省略号（避免一贴长文本就把列表撑爆） */
function makeTitle(text: string) {
  const flat = text.replace(/\s+/g, ' ').trim()
  if (!flat) return '新会话'
  const chars = Array.from(flat)
  return chars.length > 14 ? `${chars.slice(0, 14).join('')}…` : flat
}

function sanitizeMessages(list: unknown): ChatMsg[] {
  if (!Array.isArray(list)) return []
  return list
    .filter((m: any) => m && (m.role === 'user' || m.role === 'ai') && typeof m.text === 'string')
    .slice(-CHAT_MAX)
    .map((m: any) => ({
      role: m.role as 'user' | 'ai',
      text: String(m.text).slice(0, 8000),
      template: !!m.template,
    }))
}

/** 单条会话容错读取：字段缺省就地补，脏数据只丢这一条，不让整库作废 */
function normalizeSession(raw: any): Session | null {
  if (!raw || typeof raw !== 'object' || typeof raw.id !== 'string' || !raw.id) return null
  const messages = sanitizeMessages(raw.messages)
  // 没有消息的会话不进历史：它和「空态」是同一件事，落盘只会留下打不开的空壳
  if (!messages.length) return null
  const createdAt = Number.isFinite(raw.createdAt) ? Number(raw.createdAt) : Date.now()
  const updatedAt = Number.isFinite(raw.updatedAt) ? Number(raw.updatedAt) : createdAt
  const firstAsk = messages.find((m) => m.role === 'user')?.text || messages[0].text
  return {
    id: raw.id,
    title: typeof raw.title === 'string' && raw.title.trim() ? raw.title.slice(0, 60) : makeTitle(firstAsk),
    createdAt,
    updatedAt,
    messages,
    dropped: Number.isFinite(raw.dropped) ? Math.max(0, Math.trunc(raw.dropped)) : 0,
  }
}

/** 旧版单会话数组（chat.v1）：只在迁移时读一次 */
function loadLegacyChat(): ChatMsg[] {
  try {
    const raw = localStorage.getItem(CHAT_KEY)
    if (!raw) return []
    return sanitizeMessages(JSON.parse(raw))
  } catch {
    return []
  }
}

function readStore(): StoreV1 | null {
  try {
    const raw = localStorage.getItem(SESSIONS_KEY)
    if (!raw) return null
    const parsed = JSON.parse(raw)
    if (!parsed || parsed.v !== 1 || !Array.isArray(parsed.sessions)) return null
    const sessions: Session[] = parsed.sessions
      .map(normalizeSession)
      .filter((s: Session | null): s is Session => !!s)
      .slice(0, SESSION_MAX)
    const active =
      typeof parsed.activeId === 'string' && sessions.some((s) => s.id === parsed.activeId)
        ? (parsed.activeId as string)
        : null
    return { v: 1, activeId: active, sessions }
  } catch {
    return null
  }
}

function writeStore(store: StoreV1) {
  try {
    localStorage.setItem(SESSIONS_KEY, JSON.stringify(store))
    return true
  } catch {
    storageDead.value = true
    return false
  }
}

function loadStore(): StoreV1 {
  const fresh = readStore()
  if (fresh) return fresh
  const legacy = loadLegacyChat()
  // 旧值损坏或本来就是空：直接进空态，不报错也不留半截数据
  if (!legacy.length) return { v: 1, activeId: null, sessions: [] }
  const now = Date.now()
  const migrated: Session = {
    id: newSessionId(),
    title: makeTitle(legacy.find((m) => m.role === 'user')?.text || legacy[0].text),
    createdAt: now,
    updatedAt: now,
    messages: legacy,
    dropped: 0,
  }
  const store: StoreV1 = { v: 1, activeId: migrated.id, sessions: [migrated] }
  // 先写新键并回读校验，确认真的落地了再删旧键：中途写失败（配额 / 隐私模式）时
  // 旧数据还在，下次进来还能再迁一次，不会两头皆空。
  if (writeStore(store)) {
    try {
      const check = JSON.parse(localStorage.getItem(SESSIONS_KEY) || 'null')
      if (check?.v === 1 && Array.isArray(check.sessions) && check.sessions.length) {
        localStorage.removeItem(CHAT_KEY)
      }
    } catch {
      /* 回读校验失败就当作没迁成功，旧键留着 */
    }
  }
  return store
}

const code = ref('')
const stdin = ref('')
const running = ref(false)
const result = ref<PracticeResult | null>(null) // restored in onMounted
const dirty = ref(false)
const snippetId = ref('')
const chatInput = ref('')
const chatInputEl = ref<HTMLTextAreaElement | null>(null)
const asking = ref(false)
const chatError = ref('')
const chatListEl = ref<HTMLElement | null>(null)
const copyHint = ref('')
let copyTimer: number | undefined

/* —— 多会话状态 —— */
const bootStore = loadStore()
const sessions = ref<Session[]>(bootStore.sessions)
const activeId = ref<string | null>(bootStore.activeId)
const activeSession = computed(() => sessions.value.find((s) => s.id === activeId.value) ?? null)
/** 模板沿用 chat.length / v-for="chat"：把它做成「当前会话的消息」，气泡结构一行都不用改 */
const chat = computed<ChatMsg[]>(() => activeSession.value?.messages ?? [])
/** 在途请求锁定的会话；回答回来写它，而不是「用户此刻正看着的那条」 */
const askingSessionId = ref<string | null>(null)

function sessionById(id: string | null) {
  if (!id) return null
  return sessions.value.find((s) => s.id === id) ?? null
}

/** 只在真正发出第一条消息时建会话：进页面凭空多一个空会话，历史列表会全是空壳 */
function ensureSession(): Session {
  const cur = activeSession.value
  if (cur) return cur
  const now = Date.now()
  const seed: Session = {
    id: newSessionId(),
    title: '新会话',
    createdAt: now,
    updatedAt: now,
    messages: [],
    dropped: 0,
  }
  sessions.value = [...sessions.value, seed]
  activeId.value = seed.id
  trimSessions()
  // 读回代理而不是直接用 seed：改原始对象不会触发视图更新
  return activeSession.value ?? seed
}

/** 超上限时按 updatedAt 淘汰最旧的；正在看和正在回答的两条不能动，淘汰静默 */
function capSessions(list: Session[], protectIds?: string[]): Session[] {
  if (list.length <= SESSION_MAX) return list
  const keep = new Set<string>()
  if (activeId.value) keep.add(activeId.value)
  if (askingSessionId.value) keep.add(askingSessionId.value)
  // 撤销恢复的是整批，必须整批保护，否则「恢复三条又立刻踢掉两条」
  for (const id of protectIds ?? []) keep.add(id)
  const victims = list
    .filter((s) => !keep.has(s.id))
    .sort((a, b) => a.updatedAt - b.updatedAt)
    .slice(0, list.length - SESSION_MAX)
  if (!victims.length) return list
  const drop = new Set(victims.map((s) => s.id))
  return list.filter((s) => !drop.has(s.id))
}

function trimSessions(protectIds?: string[]) {
  const next = capSessions(sessions.value, protectIds)
  if (next.length === sessions.value.length) return
  // 被淘汰的也要记进 removedIds，否则下次写回会从磁盘数据里把它们带回来
  for (const s of sessions.value) if (!next.includes(s)) removedIds.add(s.id)
  sessions.value = next
}

function appendMessage(session: Session, msg: ChatMsg) {
  session.messages.push(msg)
  if (session.messages.length > CHAT_MAX) {
    session.dropped += session.messages.length - CHAT_MAX
    session.messages.splice(0, session.messages.length - CHAT_MAX)
  }
  // 标题只在首条提问时定下：后续追问不该让历史列表里的名字一直变
  if (msg.role === 'user' && session.title === '新会话') session.title = makeTitle(msg.text)
  session.updatedAt = Date.now()
}

function persistSessions() {
  // 写前重读整库：多标签同开时直接整体覆盖会抹掉别人刚建的会话。
  // 以磁盘为底，内存里的会话覆盖同 id、追加新 id，再整体写回。
  const disk = readStore()
  const merged: Session[] = []
  const seen = new Set<string>()
  for (const s of disk?.sessions ?? []) {
    if (removedIds.has(s.id) || seen.has(s.id)) continue
    merged.push(sessions.value.find((x) => x.id === s.id) ?? s)
    seen.add(s.id)
  }
  for (const s of sessions.value) {
    // 空会话永不落盘
    if (seen.has(s.id) || removedIds.has(s.id) || !s.messages.length) continue
    merged.push(s)
    seen.add(s.id)
  }
  writeStore({ v: 1, activeId: activeId.value, sessions: capSessions(merged) })
}

function loadLastRun(): PracticeResult | null {
  try {
    const raw = sessionStorage.getItem(LAST_RUN_KEY)
    if (!raw) return null
    const parsed = JSON.parse(raw)
    if (!parsed || typeof parsed !== 'object' || typeof parsed.verdict !== 'string') return null
    return {
      verdict: parsed.verdict,
      stdout: typeof parsed.stdout === 'string' ? parsed.stdout : '',
      message: typeof parsed.message === 'string' ? parsed.message : undefined,
      timeMs: typeof parsed.timeMs === 'number' ? parsed.timeMs : undefined,
      sandbox: typeof parsed.sandbox === 'string' ? parsed.sandbox : undefined,
    }
  } catch {
    return null
  }
}

function persistLastRun(next: PracticeResult | null) {
  try {
    if (!next) {
      sessionStorage.removeItem(LAST_RUN_KEY)
      return
    }
    sessionStorage.setItem(LAST_RUN_KEY, JSON.stringify(next))
  } catch {
    /* ignore */
  }
}
const editorEl = ref<HTMLElement | null>(null)

/* —— 左栏题目：从题库导入，作为 AI 提问的上下文 —— */
const PROBLEM_KEY = 'codepath.practice.problem.v1'
type ProblemBrief = { id: number; slug: string; title: string; difficulty: string }
type ProblemFull = ProblemBrief & {
  descriptionMd?: string
  hintMd?: string
  solutionMd?: string
  timeLimitMs?: number
  memoryLimitMb?: number
  samples?: Array<{ input: string; output: string }>
  local?: boolean
}
const problem = ref<ProblemFull | null>(null)
const problemLoading = ref(false)
const problemError = ref('')
const pickerOpen = ref(false)
const pickerSource = ref<'bank' | 'local'>('bank')
const localDraft = ref({ title: '', descriptionMd: '' })
const localImportError = ref('')
const canImportLocal = computed(
  () => !!localDraft.value.title.trim() && !!localDraft.value.descriptionMd.trim(),
)
const modelMenuOpen = ref(false)
const modelMenuWrap = ref<HTMLElement | null>(null)
const problemQuery = ref('')
const problemList = ref<ProblemBrief[]>([])
const problemListLoading = ref(false)
const problemListError = ref('')
const problemHtml = computed(() => renderProblemMd(problem.value?.descriptionMd || ''))
const filteredProblems = computed(() => {
  const q = problemQuery.value.trim().toLowerCase()
  const list = q
    ? problemList.value.filter((p) => p.title.toLowerCase().includes(q) || p.slug.toLowerCase().includes(q))
    : problemList.value
  return list.slice(0, 80)
})

function diffLabel(d: string) {
  const map: Record<string, string> = { EASY: '简单', MEDIUM: '中等', HARD: '困难' }
  return map[(d || '').toUpperCase()] || d || '—'
}

/** 样例文本：题库里换行常被存成字面 \n，展示前还原 */
function prettyText(s?: string) {
  const v = normalizeBreaks(s || '').trim()
  return v || '（无）'
}

function persistProblem() {
  try {
    if (problem.value) {
      if (problem.value.local) {
        localStorage.setItem(
          PROBLEM_KEY,
          JSON.stringify({
            local: true,
            slug: problem.value.slug,
            title: problem.value.title,
            difficulty: problem.value.difficulty,
            descriptionMd: problem.value.descriptionMd || '',
          }),
        )
      } else {
        localStorage.setItem(
          PROBLEM_KEY,
          JSON.stringify({
            slug: problem.value.slug,
            title: problem.value.title,
            difficulty: problem.value.difficulty,
          }),
        )
      }
    } else {
      localStorage.removeItem(PROBLEM_KEY)
    }
  } catch {
    /* 隐私模式下写不进去，不影响当前会话 */
  }
}

async function loadProblem(slug: string) {
  problemLoading.value = true
  problemError.value = ''
  try {
    const { data } = await http.get<ProblemFull>(`/problems/${slug}`)
    problem.value = data
    persistProblem()
    pickerOpen.value = false
  } catch (e: any) {
    problemError.value = e?.message || '题目加载失败'
  } finally {
    problemLoading.value = false
  }
}

function clearProblem() {
  problem.value = null
  problemError.value = ''
  pickerOpen.value = false
  persistProblem()
}

function closePicker() {
  pickerOpen.value = false
  problemQuery.value = ''
}

async function loadProblemList() {
  problemListLoading.value = true
  problemListError.value = ''
  try {
    const { data } = await http.get<ProblemBrief[]>('/problems')
    problemList.value = data || []
  } catch (e: any) {
    problemListError.value = e?.message || '题库加载失败'
  } finally {
    problemListLoading.value = false
  }
}

function openPicker() {
  pickerOpen.value = true
  pickerSource.value = 'bank'
  localImportError.value = ''
  if (!problemList.value.length && !problemListLoading.value) void loadProblemList()
}

function importLocalProblem() {
  localImportError.value = ''
  const title = localDraft.value.title.trim()
  const descriptionMd = localDraft.value.descriptionMd.trim()
  if (!title || !descriptionMd) {
    localImportError.value = '标题与题面都要填'
    return
  }
  const slug = `local-${Date.now().toString(36)}`
  problem.value = {
    id: -Date.now(),
    slug,
    title,
    difficulty: 'LOCAL',
    descriptionMd,
    samples: [],
    local: true,
  }
  persistProblem()
  pickerOpen.value = false
}

function onLocalFile(e: Event) {
  const input = e.target as HTMLInputElement
  const file = input.files?.[0]
  input.value = ''
  if (!file) return
  const reader = new FileReader()
  reader.onload = () => {
    const text = String(reader.result || '')
    if (!localDraft.value.title.trim()) {
      localDraft.value.title = file.name.replace(/\.(md|txt)$/i, '')
    }
    localDraft.value.descriptionMd = text
  }
  reader.onerror = () => {
    localImportError.value = '文件读取失败'
  }
  reader.readAsText(file)
}

function toggleModelMenu() {
  modelMenuOpen.value = !modelMenuOpen.value
  if (modelMenuOpen.value) settings.refreshProfiles()
}

async function switchToProfile(p: AiModelProfile) {
  try {
    await settings.applyProfile(p)
    modelMenuOpen.value = false
  } catch {
    /* 错误会写进 settings.error；仍可打开设置排查 */
    openModelSettings()
  }
}

function onModelMenuDoc(e: PointerEvent) {
  if (!modelMenuOpen.value) return
  const t = e.target as Node | null
  if (t && modelMenuWrap.value?.contains(t)) return
  modelMenuOpen.value = false
}

/** 恢复上次导入的题目：站内题只记 slug 回源；本地题整份缓存 */
function restoreProblem() {
  try {
    const raw = localStorage.getItem(PROBLEM_KEY)
    if (!raw) return
    const saved = JSON.parse(raw)
    if (saved?.local && saved.title && saved.descriptionMd) {
      problem.value = {
        id: -1,
        slug: String(saved.slug || 'local'),
        title: String(saved.title),
        difficulty: String(saved.difficulty || 'LOCAL'),
        descriptionMd: String(saved.descriptionMd),
        samples: [],
        local: true,
      }
      return
    }
    if (saved?.slug) void loadProblem(String(saved.slug))
  } catch {
    /* ignore */
  }
}

/** 把题面拼进提问：模型看不懂的问题，多半是缺了题目背景 */
function questionWithProblem(q: string) {
  const p = problem.value
  if (!p) return q
  const desc = normalizeBreaks(p.descriptionMd || '').trim().slice(0, 1600)
  const samples = (p.samples || [])
    .slice(0, 2)
    .map((s, i) => `样例${i + 1}：输入 ${prettyText(s.input).replace(/\n+/g, ' ')} → 输出 ${prettyText(s.output).replace(/\n+/g, ' ')}`)
    .join('\n')
  const head = `【当前题目】${p.title}${desc ? '\n' + desc : ''}${samples ? '\n' + samples : ''}`
  return `${head}\n\n【我的问题】${q}`
}

/* —— 代码区 / 对话区可拖动分隔 —— */
const SPLIT_MIN = 30
const SPLIT_MAX = 72
const workspaceEl = ref<HTMLElement | null>(null)
function clampSplit(pct: number) {
  return Math.min(SPLIT_MAX, Math.max(SPLIT_MIN, Math.round(pct)))
}
function loadSplit() {
  try {
    const raw = Number(localStorage.getItem(SPLIT_KEY))
    if (Number.isFinite(raw) && raw > 0) return clampSplit(raw)
  } catch {
    /* ignore */
  }
  return 60
}
const editorPct = ref(loadSplit())
const splitting = ref(false)
let splitFrom = { x: 0, pct: 60, width: 0 }

function persistSplit() {
  try {
    localStorage.setItem(SPLIT_KEY, String(editorPct.value))
  } catch {
    /* ignore */
  }
}

function onSplitStart(e: PointerEvent) {
  const host = workspaceEl.value
  if (!host || e.button !== 0) return
  // 拖分栏既不触发 resize 也不触发 scroll，只是按钮位移；不关掉浮层它就会脱钩飘在原地
  closeHistory()
  // 左栏题目是固定宽，拖拽只在「代码区 + 对话区」的可用宽度里折算百分比
  const paneW = (host.querySelector('.problem-pane') as HTMLElement | null)?.getBoundingClientRect().width ?? 0
  const usable = Math.max(160, host.getBoundingClientRect().width - paneW - 9)
  splitFrom = {
    x: e.clientX,
    pct: editorPct.value,
    width: usable,
  }
  splitting.value = true
  ;(e.currentTarget as HTMLElement).setPointerCapture(e.pointerId)
  e.preventDefault()
}

function onSplitMove(e: PointerEvent) {
  if (!splitting.value || !splitFrom.width) return
  // 手柄占 9px，按可用宽度折算成百分比，拖到哪儿线就跟到哪儿
  const dx = e.clientX - splitFrom.x
  editorPct.value = clampSplit(splitFrom.pct + (dx / splitFrom.width) * 100)
}

function onSplitEnd(e: PointerEvent) {
  if (!splitting.value) return
  splitting.value = false
  const el = e.currentTarget as HTMLElement
  if (el.hasPointerCapture?.(e.pointerId)) el.releasePointerCapture(e.pointerId)
  persistSplit()
}

function onSplitReset() {
  editorPct.value = 60
  persistSplit()
}

function onSplitKeydown(e: KeyboardEvent) {
  if (e.key === 'ArrowLeft' || e.key === 'ArrowRight') {
    e.preventDefault()
    editorPct.value = clampSplit(editorPct.value + (e.key === 'ArrowLeft' ? -2 : 2))
    persistSplit()
  } else if (e.key === 'Home') {
    e.preventDefault()
    onSplitReset()
  }
}
const outputOpen = ref(false)
const outDragging = ref(false)
const outResizing = ref(false)
const outPlaced = ref(false)
const outX = ref(0)
const outY = ref(0)
const outW = ref(420)
const outH = ref(280)
const OUT_MIN_W = 280
const OUT_MIN_H = 160
type OutEdge = 'n' | 's' | 'e' | 'w' | 'ne' | 'nw' | 'se' | 'sw'
const outEdges: OutEdge[] = ['n', 's', 'e', 'w', 'ne', 'nw', 'se', 'sw']
let editor: Monaco.editor.IStandaloneCodeEditor | null = null
/** 玻璃主题只注册一次，重复 defineTheme 会覆盖同 id 并触发一次重绘 */
let themesReady = false
let monacoApi: typeof Monaco | null = null

const outWinStyle = computed(() => ({
  left: `${outX.value}px`,
  top: `${outY.value}px`,
  width: `${outW.value}px`,
  height: `${outH.value}px`,
}))

function clampOutputWindow() {
  const maxW = Math.max(OUT_MIN_W, window.innerWidth - 16)
  const maxH = Math.max(OUT_MIN_H, window.innerHeight - 16)
  outW.value = Math.min(Math.max(outW.value, OUT_MIN_W), maxW)
  outH.value = Math.min(Math.max(outH.value, OUT_MIN_H), maxH)
  outX.value = Math.min(Math.max(8, outX.value), Math.max(8, window.innerWidth - outW.value - 8))
  outY.value = Math.min(Math.max(8, outY.value), Math.max(8, window.innerHeight - outH.value - 8))
}

function loadOutGeo() {
  try {
    const raw = localStorage.getItem(OUT_GEO_KEY)
    if (!raw) return false
    const g = JSON.parse(raw)
    if (!g || typeof g !== 'object') return false
    if (![g.x, g.y, g.w, g.h].every((n) => typeof n === 'number' && Number.isFinite(n))) return false
    outX.value = g.x
    outY.value = g.y
    outW.value = g.w
    outH.value = g.h
    return true
  } catch {
    return false
  }
}

function saveOutGeo() {
  try {
    localStorage.setItem(
      OUT_GEO_KEY,
      JSON.stringify({ x: outX.value, y: outY.value, w: outW.value, h: outH.value }),
    )
  } catch {
    /* ignore */
  }
}

function placeOutputWindow() {
  if (!loadOutGeo()) {
    outW.value = Math.min(460, window.innerWidth - 24)
    outH.value = Math.min(320, window.innerHeight - 24)
    outX.value = Math.max(12, window.innerWidth - outW.value - 24)
    outY.value = Math.max(12, window.innerHeight - outH.value - 24)
  }
  outPlaced.value = true
  clampOutputWindow()
}

function openOutputWindow() {
  if (!outputOpen.value || !outPlaced.value) placeOutputWindow()
  outputOpen.value = true
}

function clearOutput() {
  result.value = null
  persistLastRun(null)
}

async function copyOutput() {
  try {
    await navigator.clipboard.writeText(outputText.value)
    copyHint.value = '已复制'
    if (copyTimer) window.clearTimeout(copyTimer)
    copyTimer = window.setTimeout(() => {
      copyHint.value = ''
    }, 1400)
  } catch {
    copyHint.value = '失败'
    if (copyTimer) window.clearTimeout(copyTimer)
    copyTimer = window.setTimeout(() => {
      copyHint.value = ''
    }, 1400)
  }
}

function openPlugins() {
  settings.openPicker('plugins')
}

function openModelSettings() {
  modelMenuOpen.value = false
  settings.openPicker('model')
  if (auth.token && !settings.ai) {
    void settings.loadAiModel().catch(() => undefined)
  }
}

function persistDraftFor(lang: string) {
  if (!lang) return
  saveDraft(lang, {
    code: editor?.getValue() || code.value,
    stdin: stdin.value,
    dirty: dirty.value,
  })
}

function persistCurrentDraft() {
  persistDraftFor(language.value)
}

function onOutDragStart(e: PointerEvent) {
  if (e.button !== 0) return
  const target = e.target as HTMLElement | null
  if (target?.closest('button')) return
  e.preventDefault()
  const startX = e.clientX
  const startY = e.clientY
  const originX = outX.value
  const originY = outY.value
  outDragging.value = true
  const onMove = (ev: PointerEvent) => {
    outX.value = originX + (ev.clientX - startX)
    outY.value = originY + (ev.clientY - startY)
    clampOutputWindow()
  }
  const onUp = () => {
    outDragging.value = false
    saveOutGeo()
    window.removeEventListener('pointermove', onMove)
    window.removeEventListener('pointerup', onUp)
  }
  window.addEventListener('pointermove', onMove)
  window.addEventListener('pointerup', onUp)
}

function onOutResizeStart(edge: OutEdge, e: PointerEvent) {
  if (e.button !== 0) return
  e.preventDefault()
  e.stopPropagation()
  const startX = e.clientX
  const startY = e.clientY
  const originX = outX.value
  const originY = outY.value
  const originW = outW.value
  const originH = outH.value
  const moveX = edge.includes('e') || edge.includes('w')
  const moveY = edge.includes('n') || edge.includes('s')
  outResizing.value = true
  const onMove = (ev: PointerEvent) => {
    const dx = ev.clientX - startX
    const dy = ev.clientY - startY
    let nextX = originX
    let nextY = originY
    let nextW = originW
    let nextH = originH
    if (moveX) {
      if (edge.includes('e')) nextW = originW + dx
      else {
        nextW = originW - dx
        nextX = originX + dx
      }
    }
    if (moveY) {
      if (edge.includes('s')) nextH = originH + dy
      else {
        nextH = originH - dy
        nextY = originY + dy
      }
    }
    if (nextW < OUT_MIN_W) {
      if (edge.includes('w')) nextX = originX + originW - OUT_MIN_W
      nextW = OUT_MIN_W
    }
    if (nextH < OUT_MIN_H) {
      if (edge.includes('n')) nextY = originY + originH - OUT_MIN_H
      nextH = OUT_MIN_H
    }
    outX.value = nextX
    outY.value = nextY
    outW.value = nextW
    outH.value = nextH
    clampOutputWindow()
  }
  const onUp = () => {
    outResizing.value = false
    saveOutGeo()
    window.removeEventListener('pointermove', onMove)
    window.removeEventListener('pointerup', onUp)
  }
  window.addEventListener('pointermove', onMove)
  window.addEventListener('pointerup', onUp)
}

function onViewportResize() {
  if (outputOpen.value) {
    clampOutputWindow()
    saveOutGeo()
  }
}

const snippets = computed(() => languageSnippets(language.value))
const snippetOptions = computed(() => [
  { value: '', label: '选择片段…' },
  ...snippets.value.map((s) => ({ value: s.id, label: s.label })),
])

const isErrorVerdict = computed(() => {
  const v = (result.value?.verdict || '').toUpperCase()
  return ['CE', 'RE', 'TLE', 'SYSTEM_ERROR', 'WA'].includes(v)
})
const outputText = computed(() => {
  if (!result.value) return '点击「运行」在沙箱中执行代码'
  const parts: string[] = []
  if (result.value.stdout) parts.push(result.value.stdout.replace(/\s+$/, ''))
  if (result.value.message) parts.push(result.value.message)
  if (result.value.timeMs != null) parts.push(`\n—— ${result.value.timeMs}ms · ${result.value.sandbox || ''}`)
  return parts.join('\n') || '(无输出)'
})

async function scrollChat() {
  await nextTick()
  const el = chatListEl.value
  if (el) el.scrollTop = el.scrollHeight
}

/* —— 历史会话浮层 —— */
/** 与 CSS 里 .chat-hist 的 min(280px, 100vw - 24px) 对齐，JS 先算出宽度再定位 */
const HISTORY_WIDTH = 280
const historyOpen = ref(false)
const historyBtnEl = ref<HTMLButtonElement | null>(null)
const historyPanelEl = ref<HTMLElement | null>(null)
const historyStyle = ref<Record<string, string>>({})
/** 键盘高亮项（会话 id），与活动会话分开：移动高亮不该立刻切走当前会话 */
const historyActive = ref<string | null>(null)

/* —— 撤销条 —— */
type UndoItem = { session: Session; index: number }
/**
 * 一批撤销。删除与「全部清空」共用：清空只是把全部会话当一批塞进来，
 * 这样同一个浮层里不会并存「可撤销」和「二次确认」两种破坏性范式。
 * 连续操作追加进同一批（不是覆盖），否则「连删三条」只能救回最后一条。
 */
const undoState = ref<{ kind: 'delete' | 'clear'; items: UndoItem[] } | null>(null)
/** 本批撤销的起点：倒计时线靠它算「已经过去多久」，元素重挂载也不会撒谎 */
const undoStartedAt = ref<number | null>(null)
/** 常驻 live region 的文案。挂在 v-if 节点上读屏多数不播报，所以单独常驻一条 */
const undoAnnounce = ref('')
let undoTimer: number | undefined

const undoLabel = computed(() => {
  const u = undoState.value
  if (!u) return ''
  const n = u.items.length
  // 不带书名号：会话标题里本身可能有引号，套两层会歧义
  if (u.kind === 'clear') return `已清空 ${n} 个会话`
  return `已删除 ${n} 个会话`
})

/**
 * 倒计时线的起始偏移。必须是**方法**而不是 computed：
 * computed 只依赖 undoStartedAt / undoState，主区那份先渲染算成 0 之后会被缓存，
 * 浮层三秒后挂载时拿到缓存里的 0，线又从头跑满格。
 * 50ms 量化是为了让相邻重渲染落在同一个字符串上，Vue 跳过 patch，动画才不会被打断。
 */
function undoElapsedMs() {
  if (!undoStartedAt.value) return 0
  return Math.min(6000, Math.round((Date.now() - undoStartedAt.value) / 50) * 50)
}

const sortedSessions = computed(() => sessions.value.slice().sort((a, b) => b.updatedAt - a.updatedAt))

const historyGroups = computed(() => {
  // 面板关着不算：每次打开重新分组，分组与相对时间才不会是上一次的
  if (!historyOpen.value) return [] as Array<{ key: string; label: string; items: Session[] }>
  const dayStart = new Date()
  dayStart.setHours(0, 0, 0, 0)
  const groups: Array<{ key: string; label: string; items: Session[] }> = []
  for (const s of sortedSessions.value) {
    const key = s.updatedAt >= dayStart.getTime() ? 'today' : 'older'
    let group = groups.find((g) => g.key === key)
    if (!group) {
      group = { key, label: key === 'today' ? '今天' : '更早', items: [] }
      groups.push(group)
    }
    group.items.push(s)
  }
  return groups
})

/** 键盘上下移动要一条扁平的顺序，跨分组保持「今天 → 更早」的视觉顺序 */
const historyItems = computed(() => historyGroups.value.flatMap((g) => g.items))

function timeAgo(ts: number) {
  const now = Date.now()
  const diff = Math.max(0, now - ts)
  if (diff < 60_000) return '刚刚'
  if (diff < 3_600_000) return `${Math.floor(diff / 60_000)} 分钟前`
  if (diff < 86_400_000) return `${Math.floor(diff / 3_600_000)} 小时前`
  const dayStart = new Date(now)
  dayStart.setHours(0, 0, 0, 0)
  // 跨过今天零点但不足 24 小时的已经在上一行按小时显示了；这里只剩「日历意义上的昨天」
  if (ts >= dayStart.getTime() - 86_400_000 && ts < dayStart.getTime()) return '昨天'
  const d = new Date(ts)
  return `${d.getMonth() + 1} 月 ${d.getDate()} 日`
}

function placeHistory() {
  const el = historyBtnEl.value
  if (!el) return
  const r = el.getBoundingClientRect()
  // 以对话栏宽度为上限：最窄分栏（280px）下按视口夹会向左压到代码编辑器上
  const pane = el.closest('.chat-block') as HTMLElement | null
  const paneRect = pane?.getBoundingClientRect()
  const paneW = paneRect?.width ?? window.innerWidth
  const width = Math.min(HISTORY_WIDTH, Math.max(180, paneW - 16))
  // 右边缘对齐按钮，再整体夹进视口与对话栏：按钮贴着右边缘时浮层也不会越界
  const minLeft = (paneRect?.left ?? 0) + 4
  const left = Math.min(Math.max(minLeft, r.right - width), Math.max(minLeft, window.innerWidth - width - 8))
  historyStyle.value = {
    top: `${Math.round(r.bottom + 6)}px`,
    left: `${Math.round(left)}px`,
    width: `${Math.round(width)}px`,
  }
}

function focusHistoryItem(id: string | null) {
  historyActive.value = id
  if (id) {
    const node = historyPanelEl.value?.querySelector<HTMLElement>(`[data-sid="${id}"] .chat-hist__main`)
    if (node) {
      node.focus()
      return
    }
  }
  // 没有可落焦的会话项（空列表）时，把焦点挂在浮层本身：Esc、Tab 仍然可用
  historyPanelEl.value?.focus()
}

async function openHistory() {
  if (historyOpen.value) return
  placeHistory()
  historyActive.value = activeId.value ?? sortedSessions.value[0]?.id ?? null
  historyOpen.value = true
  window.addEventListener('resize', onHistoryViewportResize)
  window.addEventListener('scroll', onHistoryScroll, true)
  document.addEventListener('pointerdown', onHistoryOutside, true)
  await nextTick()
  focusHistoryItem(historyActive.value)
}

function closeHistory(focusBtn = false) {
  if (!historyOpen.value) return
  historyOpen.value = false
  historyActive.value = null
  window.removeEventListener('resize', onHistoryViewportResize)
  window.removeEventListener('scroll', onHistoryScroll, true)
  document.removeEventListener('pointerdown', onHistoryOutside, true)
  if (historyRaf) {
    cancelAnimationFrame(historyRaf)
    historyRaf = 0
  }
  if (focusBtn) historyBtnEl.value?.focus()
}

function toggleHistory() {
  if (historyOpen.value) closeHistory(true)
  else void openHistory()
}

/** 位置是算出来的，窗口一变就失准；直接关掉比追着重算更稳，也不会飘在半空 */
function onHistoryViewportResize() {
  closeHistory()
}

let historyRaf = 0
function onHistoryScroll(e: Event) {
  // 关掉太粗暴：聊天列表、题目栏的局部滚动根本不会移动触发按钮。
  // 改成按帧重新贴回按钮，页面滚动时浮层才会跟着走而不是消失。
  const t = e.target as Node | null
  if (t && historyPanelEl.value?.contains(t)) return
  if (historyRaf) return
  historyRaf = requestAnimationFrame(() => {
    historyRaf = 0
    if (historyOpen.value) placeHistory()
  })
}

function onHistoryOutside(e: PointerEvent) {
  const t = e.target as Node | null
  if (!t) return
  // 触发按钮自己不参与「点外部关闭」，否则 pointerdown 关掉、紧接着 click 又开回来
  if (historyBtnEl.value?.contains(t) || historyPanelEl.value?.contains(t)) return
  closeHistory()
}

function moveHistory(step: number) {
  const items = historyItems.value
  if (!items.length) return
  const cur = items.findIndex((s) => s.id === historyActive.value)
  const next = cur < 0 ? (step > 0 ? 0 : items.length - 1) : (cur + step + items.length) % items.length
  focusHistoryItem(items[next].id)
}

function onHistoryKeydown(e: KeyboardEvent) {
  const items = historyItems.value
  switch (e.key) {
    case 'Escape':
      e.preventDefault()
      e.stopPropagation()
      closeHistory(true)
      return
    case 'ArrowDown':
      e.preventDefault()
      moveHistory(1)
      return
    case 'ArrowUp':
      e.preventDefault()
      moveHistory(-1)
      return
    case 'Home':
      e.preventDefault()
      if (items.length) focusHistoryItem(items[0].id)
      return
    case 'End':
      e.preventDefault()
      if (items.length) focusHistoryItem(items[items.length - 1].id)
      return
    case 'Delete': {
      const target = historyActive.value
      if (!target) return
      e.preventDefault()
      deleteSession(target)
      // 删完把焦点挪到新的首项，键盘流不断在半空；一条不剩就收起浮层，别留个空壳
      const nextId = historyItems.value[0]?.id ?? null
      if (nextId) void nextTick(() => focusHistoryItem(nextId))
      else closeHistory(true)
      return
    }
    case 'Tab': {
      // Tab 约束在浮层内：列表项全是真按钮，按 DOM 顺序循环即可
      const nodes = Array.from(historyPanelEl.value?.querySelectorAll<HTMLElement>('button') ?? [])
      if (!nodes.length) return
      e.preventDefault()
      const i = nodes.indexOf(document.activeElement as HTMLElement)
      const next = i < 0 ? 0 : (i + (e.shiftKey ? -1 : 1) + nodes.length) % nodes.length
      nodes[next]?.focus()
      return
    }
  }
}

/* —— 切换 / 新建 / 删除 —— */
function switchSession(id: string) {
  const changed = id !== activeId.value
  if (changed) {
    activeId.value = id
    chatError.value = ''
    persistSessions()
  }
  closeHistory()
  if (changed) void scrollChat()
  // 浮层关闭后焦点交回输入框，用户可以直接接着问
  void nextTick(() => chatInputEl.value?.focus())
}

function startNewSession() {
  // 已经是空态/空会话：再点一次没有意义，只把焦点送回输入框
  const cur = activeSession.value
  if (!cur || !cur.messages.length) {
    void nextTick(() => chatInputEl.value?.focus())
    return
  }
  // 用空态当「新会话」：不预先建一条空记录，输入框里的草稿也不动
  activeId.value = null
  chatError.value = ''
  closeHistory()
  persistSessions()
  void nextTick(() => chatInputEl.value?.focus())
}

/** 头部垃圾桶与浮层行内 × 共用：语义统一为「删除会话」，不存在第二个「清空消息」语义 */
function deleteSession(id: string) {
  const index = sessions.value.findIndex((s) => s.id === id)
  if (index < 0) return
  const victim = sessions.value[index]
  removedIds.add(id)
  sessions.value = sessions.value.filter((s) => s.id !== id)
  if (activeId.value === id) {
    // 删的是当前会话：切到剩下最新的那条；一条不剩就回空态，不补建空会话
    const next = sessions.value.slice().sort((a, b) => b.updatedAt - a.updatedAt)[0]
    activeId.value = next?.id ?? null
    chatError.value = ''
    void scrollChat()
  }
  armUndo([{ session: victim, index }], 'delete', `已删除会话「${victim.title || '新会话'}」，6 秒内可撤销`)
  persistSessions()
}

function deleteActiveSession() {
  const cur = activeSession.value
  // aria-disabled 只是观感，真正的拦截在这里
  if (!cur) return
  deleteSession(cur.id)
}

/**
 * 开一批撤销。连续删除/再次清空时**追加**进同一批而不是覆盖——
 * 覆盖会让「连删三条」只能救回最后一条。6 秒窗口每次重置。
 */
function armUndo(items: UndoItem[], kind: 'delete' | 'clear', announce: string) {
  if (undoTimer) window.clearTimeout(undoTimer)
  const prev = undoState.value
  const merged = prev ? [...prev.items, ...items] : items
  // 混批时以 clear 为准：整库被清过，文案说「已清空」比说「已删除」更准确
  const nextKind = prev?.kind === 'clear' || kind === 'clear' ? 'clear' : 'delete'
  undoState.value = { kind: nextKind, items: merged }
  undoStartedAt.value = Date.now()
  undoAnnounce.value = announce
  undoTimer = window.setTimeout(() => {
    undoState.value = null
    undoStartedAt.value = null
    undoTimer = undefined
  }, 6000)
}

function undoDelete() {
  const u = undoState.value
  if (!u) return
  if (undoTimer) window.clearTimeout(undoTimer)
  undoTimer = undefined
  undoState.value = null
  undoStartedAt.value = null
  const next = sessions.value.slice()
  // 必须按原 index **升序**插回：否则先插回靠后的一条，前面那条的 index 就全错位
  const sorted = u.items.slice().sort((a, b) => a.index - b.index)
  for (const it of sorted) {
    removedIds.delete(it.session.id)
    if (next.some((s) => s.id === it.session.id)) continue
    next.splice(Math.min(it.index, next.length), 0, it.session)
  }
  sessions.value = next
  // 整批恢复后落到最新的一条：用户刚撤销过，视线该跟过去
  const newest = sorted.slice().sort((a, b) => b.session.updatedAt - a.session.updatedAt)[0]
  if (newest) activeId.value = newest.session.id
  // 整批都要保护，否则「恢复三条又立刻踢掉两条」
  trimSessions(sorted.map((it) => it.session.id))
  persistSessions()
  void scrollChat()
  undoAnnounce.value = '已恢复'
}

function clearAllSessions() {
  const items = sessions.value.map((s, i) => ({ session: s, index: i }))
  if (!items.length) return
  for (const it of items) removedIds.add(it.session.id)
  sessions.value = []
  activeId.value = null
  chatError.value = ''
  // 不做二次点击：同一个浮层里不并存「可撤销」与「二次确认」两套破坏性范式，
  // 而且二次点击是弱防护（顺手连点两下就过去了），撤销反而救得回来。
  armUndo(items, 'clear', `已清空 ${items.length} 个会话，6 秒内可撤销`)
  persistSessions()
}

function onChatKeydown(e: KeyboardEvent) {
  if (e.key === 'Enter' && !e.shiftKey) {
    e.preventDefault()
    void askAi()
  }
}

function onGlobalKeydown(e: KeyboardEvent) {
  // ⌘/Ctrl+Z 撤销删除。浮层里按 Delete 删完，键盘用户够不到那条撤销按钮，
  // 6 秒窗口内的这个快捷键就是他们唯一的退路。
  if ((e.ctrlKey || e.metaKey) && !e.shiftKey && e.key.toLowerCase() === 'z' && undoState.value) {
    const t = e.target as HTMLElement | null
    // 输入框和编辑器里的 ⌘Z 必须留给原生撤销（那是用户在改文字，不是要撤销删除）
    if (!t?.closest('input, textarea, [contenteditable="true"], .monaco-host')) {
      e.preventDefault()
      undoDelete()
      return
    }
  }
  if (!(e.ctrlKey || e.metaKey) || e.key !== 'Enter') return
  const t = e.target as HTMLElement | null
  if (t?.closest('.chat-composer')) {
    e.preventDefault()
    void askAi()
    return
  }
  // Monaco 内部也是 textarea，允许 Ctrl+Enter 直接运行
  e.preventDefault()
  void run()
}

async function askAi(preset?: string) {
  const q = (preset ?? chatInput.value).trim()
  if (!q || asking.value) return
  if (!auth.token) {
    chatError.value = '请先登录后再使用 AI 对话'
    return
  }
  chatError.value = ''
  const session = ensureSession()
  // 锁定会话：回答回来之前用户可能已经切走或删掉，写回时必须认发起时的那一条
  const sid = session.id
  askingSessionId.value = sid
  appendMessage(session, { role: 'user', text: q })
  if (!preset) chatInput.value = ''
  asking.value = true
  persistSessions()
  await scrollChat()
  try {
    const { data } = await http.post<{ answer: string; templateResult?: boolean }>(
      '/practice/assist',
      {
        language: language.value,
        code: editor?.getValue() || code.value,
        question: questionWithProblem(q),
        stdin: stdin.value,
        stdout: result.value?.stdout || outputText.value,
      },
      { timeout: 60000 },
    )
    const target = sessionById(sid)
    // 会话已被删/已清空：结果静默丢弃，别写到别的会话里
    if (target) {
      appendMessage(target, {
        role: 'ai',
        text: data?.answer || '没有得到回答',
        template: !!data?.templateResult,
      })
      persistSessions()
    }
  } catch (e: any) {
    chatError.value =
      e?.response?.data?.message || e?.message || 'AI 对话失败'
    // 失败也把提问留在会话里（用户看得见自己问了什么），错误条单独展示
    if (sessionById(sid)) persistSessions()
  } finally {
    asking.value = false
    askingSessionId.value = null
    // 用户已经切走时别再把他正在看的那条强行拉到底
    if (activeId.value === sid) await scrollChat()
  }
}

function askAboutOutput() {
  if (!result.value || asking.value) return
  const verdict = result.value.verdict || 'UNKNOWN'
  void askAi(
    isErrorVerdict.value
      ? `这次运行结果是 ${verdict}，请根据代码与输出解释原因，并给出最小改动建议。`
      : `请解释这次运行输出（${verdict}），指出是否符合预期，如有问题给出改法。`,
  )
}

function applyEditorPlugins() {
  if (!editor) return
  editor.updateOptions(plugins.editorOptions())
}

async function ensureEditor() {
  await nextTick()
  if (!editorEl.value) return
  if (!monacoApi) monacoApi = await import('monaco-editor')
  if (!themesReady) {
    registerGlassThemes(monacoApi)
    themesReady = true
  }
  if (!editor) {
    editor = monacoApi.editor.create(editorEl.value, {
      value: code.value,
      language: monacoLanguageId(language.value),
      theme: monacoTheme(),
      automaticLayout: true,
      fontSize: 14,
      // 行距与内边距：代码不贴顶，行与行之间留出呼吸感
      lineHeight: 23,
      padding: { top: 12, bottom: 12 },
      fontFamily: 'IBM Plex Mono, ui-monospace, monospace',
      ...plugins.editorOptions(),
    })
    editor.onDidChangeModelContent(() => {
      code.value = editor?.getValue() || ''
      dirty.value = true
      persistCurrentDraft()
    })
  } else {
    monacoApi.editor.setModelLanguage(editor.getModel()!, monacoLanguageId(language.value))
    editor.setValue(code.value)
    applyEditorPlugins()
  }
}

function applyDraftOrTemplate(lang: string, forceTemplate = false) {
  if (!forceTemplate) {
    const draft = restoreDraft(lang)
    if (draft?.code) {
      code.value = draft.code
      stdin.value = draft.stdin
      dirty.value = !!draft.dirty
      return
    }
  }
  code.value = languageTemplate(lang || 'python')
  stdin.value = ''
  dirty.value = false
}

function resetTemplate() {
  applyDraftOrTemplate(language.value || 'python', true)
  snippetId.value = ''
  persistCurrentDraft()
  void ensureEditor()
}

function formatCode() {
  const src = formatByLanguage(editor?.getValue() || code.value, language.value)
  code.value = src
  dirty.value = true
  if (editor) editor.setValue(src)
}

function insertSnippet() {
  const snip = snippets.value.find((s) => s.id === snippetId.value)
  if (!snip || !editor) return
  const selection = editor.getSelection()
  if (!selection) return
  editor.executeEdits('snippet', [
    {
      range: selection,
      text: snip.body,
      forceMoveMarkers: true,
    },
  ])
  editor.focus()
  dirty.value = true
}

function onLanguageChange() {
  const next = language.value
  const prev = lastLang
  if (next === prev) return
  persistDraftFor(prev)
  snippetId.value = ''
  const hasDraft = !!restoreDraft(next)?.code
  if (hasDraft || !dirty.value || confirm('切换语言将加载该语言草稿/模板，是否继续？')) {
    applyDraftOrTemplate(next)
    lastLang = next
    try {
      localStorage.setItem(LANG_KEY, next)
    } catch {
      /* ignore */
    }
    void ensureEditor()
  } else {
    language.value = prev
  }
}

async function run() {
  let src = (editor?.getValue() || code.value).trim()
  if (!src || running.value || !canRunCurrent.value) return
  if (plugins.isEnabled('tool-format')) {
    src = formatByLanguage(src, language.value)
    if (editor && src !== editor.getValue()) editor.setValue(src)
    code.value = src
  }
  running.value = true
  result.value = null
  openOutputWindow()
  try {
    const { data } = await http.post<PracticeResult>(
      '/practice/run',
      { language: language.value, code: src, stdin: stdin.value },
      { timeout: 60000 },
    )
    result.value = data
  } catch (e: any) {
    result.value = {
      verdict: 'SYSTEM_ERROR',
      stdout: '',
      message: e?.message || '运行失败',
      sandbox: '—',
    }
  } finally {
    running.value = false
    persistLastRun(result.value)
  }
}

watch(isDark, () => {
  if (monacoApi && themesReady) monacoApi.editor.setTheme(monacoTheme())
})

watch(
  () => auth.token,
  (token) => {
    if (token && !settings.ai) {
      void settings.loadAiModel().catch(() => undefined)
    }
  },
)

watch(
  () => plugins.enabledIds.slice(),
  () => {
    const stillOk = languageOptions.value.some((o) => o.value === language.value)
    if (!stillOk && languageOptions.value[0]) {
      persistDraftFor(lastLang)
      language.value = languageOptions.value[0].value
      lastLang = language.value
      try {
        localStorage.setItem(LANG_KEY, language.value)
      } catch {
        /* ignore */
      }
      applyDraftOrTemplate(language.value)
      void ensureEditor()
    } else {
      applyEditorPlugins()
    }
  },
)

watch(stdin, () => {
  persistCurrentDraft()
})

function onBeforeUnload() {
  persistCurrentDraft()
  persistSessions()
  persistLastRun(result.value)
}

onMounted(async () => {
  if (!languageOptions.value.some((o) => o.value === language.value) && languageOptions.value[0]) {
    language.value = languageOptions.value[0].value
    lastLang = language.value
  }
  applyDraftOrTemplate(language.value)
  lastLang = language.value
  const last = loadLastRun()
  if (last) {
    /* 只恢复上一次的输出内容，不自动弹出窗口：
       每次进页面都盖住右栏，等于把用户刚要看的代码/对话挡掉。
       窗口默认关闭，要看得自己点工具栏「输出窗口」，或重新运行一次。 */
    result.value = last
  }
  window.addEventListener('resize', onViewportResize)
  window.addEventListener('keydown', onGlobalKeydown)
  window.addEventListener('beforeunload', onBeforeUnload)
  window.addEventListener('pagehide', onBeforeUnload)
  window.addEventListener('pointerdown', onModelMenuDoc)
  if (auth.token && !settings.ai) {
    void settings.loadAiModel().catch(() => undefined)
  }
  settings.refreshProfiles()
  restoreProblem()
  await ensureEditor()
  if (chat.value.length) void scrollChat()
})

onUnmounted(() => {
  persistCurrentDraft()
  persistSessions()
  persistLastRun(result.value)
  if (copyTimer) window.clearTimeout(copyTimer)
  if (undoTimer) window.clearTimeout(undoTimer)
  closeHistory()
  window.removeEventListener('resize', onViewportResize)
  window.removeEventListener('keydown', onGlobalKeydown)
  window.removeEventListener('beforeunload', onBeforeUnload)
  window.removeEventListener('pagehide', onBeforeUnload)
  window.removeEventListener('pointerdown', onModelMenuDoc)
  editor?.dispose()
  editor = null
})
</script>

<style scoped>
/* 三栏工作区需要比常规内容页更宽 */
.page--wide { max-width: min(1480px, 100%); }
.page-head {
  display: flex;
  align-items: flex-start;
  justify-content: space-between;
  gap: 16px;
  margin-bottom: 18px;
}
.page-head h1 {
  margin: 6px 0 8px;
  font-size: 28px;
  letter-spacing: -0.6px;
}
.page-head .sub {
  margin: 0;
  max-width: 42em;
  color: var(--muted);
  font-size: 13.5px;
  line-height: 1.65;
}
.page-actions {
  display: inline-flex;
  align-items: center;
  gap: 8px;
}
.sandbox-empty {
  display: flex;
  align-items: center;
  justify-content: space-between;
  gap: 12px;
  margin: 0 0 16px;
}
.sandbox {
  position: relative;
  isolation: isolate;
  padding: 0;
  overflow: hidden;
  /* 玻璃窗口：底色调成半透，让壁纸/星场透上来，再靠模糊与细亮边立住体积。
     α 直接读设置里的「窗口透明度」滑块（--glass-window-alpha），
     浅色下 --panel 是白、透出的是浅底，观感接近原来的实底，不会发灰。 */
  background-color: transparent;
  border-color: var(--glass-hairline);
  box-shadow: var(--glass-elev-2);
}
/* 玻璃底单独放伪元素：Chromium 有个坑——backdrop-filter 元素内部的部分合成层会整块不绘制，
   实测 Monaco 编辑器直接变空白。挪到与内容并列的伪元素上就恢复正常。
   用负 z-index 而不是给子元素抬 z-index：抬了会让 runbar 变成独立层叠上下文，
   下拉菜单会被后出现的代码区盖住（选择片段那个下拉就点不出来）。 */
.sandbox::before {
  content: '';
  position: absolute;
  inset: 0;
  z-index: -1;
  pointer-events: none;
  background-color: color-mix(in srgb, var(--panel) calc(var(--glass-window-alpha, 0.88) * 100%), transparent);
  -webkit-backdrop-filter: var(--glass-blur-window);
  backdrop-filter: var(--glass-blur-window);
}
.io-label-actions {
  display: inline-flex;
  align-items: center;
  gap: 10px;
}
.runbar {
  display: flex;
  flex-wrap: wrap;
  align-items: center;
  gap: 10px;
  padding: 12px 14px;
  border-bottom: 1px solid var(--line);
}
.lang { width: min(240px, 100%); }
.snip {
  display: inline-flex;
  align-items: center;
  gap: 6px;
  min-width: 0;
}
.snip :deep(.app-select),
.snip > :first-child { width: min(140px, 36vw); }
.run-hint {
  margin-left: auto;
  font-size: 12px;
  color: var(--faint);
}
.submit {
  margin-left: auto;
  display: inline-flex;
  align-items: center;
  gap: 8px;
  background: var(--solid-bg, var(--brand));
  color: var(--solid-fg, #fff);
  border: 0;
}
.run-hint + .submit { margin-left: 0; }
/* 快捷键徽标：拆成两个独立键帽，避免 ⌘ 与 ↵ 挤在一起糊成一块 */
.run-kbd {
  display: inline-flex;
  align-items: center;
  gap: 3px;
}
.run-kbd__key {
  display: inline-flex;
  align-items: center;
  justify-content: center;
  min-width: 17px;
  height: 17px;
  padding: 0 4px;
  border-radius: 4.5px;
  border: 1px solid color-mix(in srgb, currentColor 32%, transparent);
  background: color-mix(in srgb, currentColor 11%, transparent);
  font: 600 10.5px/1 var(--font-sans);
  letter-spacing: 0;
}
.run-kbd__key svg { display: block; }
.submit:disabled { opacity: 0.45; }
.stdin-inline {
  flex: 1 1 140px;
  min-width: 120px;
  max-width: 220px;
  height: 34px;
  padding: 0 10px;
  border: 1px solid var(--line);
  border-radius: 9px;
  background: var(--surface-input, var(--panel));
  color: var(--ink);
  font-size: 12.5px;
}
/* —— 左栏：题目（从题库导入，作为提问上下文） —— */
.problem-pane {
  flex: 0 0 300px;
  display: flex;
  flex-direction: column;
  min-width: 0;
  border-right: 1px solid var(--glass-hairline);
  /* 不铺自己的底色：三栏共用外层的玻璃底，整窗才是一块玻璃而不是三块板 */
  background: transparent;
}
.pp-head {
  flex: none;
  display: flex;
  align-items: center;
  justify-content: space-between;
  gap: 8px;
  height: var(--pane-head-h, 40px);
  padding: 0 12px;
  border-bottom: 1px solid var(--line);
}
.pp-title { font-size: 12px; font-weight: 650; color: var(--ink2); }
.pp-actions { display: inline-flex; gap: 10px; }
.pp-link {
  appearance: none;
  padding: 0;
  border: 0;
  background: none;
  color: var(--ink2);
  font: inherit;
  font-size: 11.5px;
  cursor: pointer;
}
.pp-link:hover { color: var(--brand); }
.pp-body {
  flex: 1;
  min-height: 0;
  overflow: auto;
  display: flex;
  flex-direction: column;
  gap: 10px;
  padding: 12px 14px 18px;
}
.pp-picker { display: flex; flex-direction: column; gap: 8px; }
.pp-tabs {
  display: grid; grid-template-columns: 1fr 1fr; gap: 4px;
  padding: 3px; border-radius: 9px; background: var(--surface-soft, var(--line-soft));
}
.pp-tab {
  height: 28px; border: 0; border-radius: 7px; background: transparent;
  color: var(--muted); font: inherit; font-size: 12.5px; cursor: pointer;
}
.pp-tab.on { background: var(--panel); color: var(--ink); box-shadow: 0 1px 0 var(--line-soft); }
.pp-local { display: flex; flex-direction: column; gap: 8px; }
.pp-local__field { display: flex; flex-direction: column; gap: 4px; font-size: 12px; color: var(--muted); }
.pp-local__ta {
  width: 100%; min-height: 140px; resize: vertical;
  padding: 8px 10px; border: 1px solid var(--line); border-radius: 8px;
  background: var(--panel); color: var(--ink); font: inherit; font-size: 12.5px; line-height: 1.5;
}
.pp-local__row { display: flex; align-items: center; justify-content: space-between; gap: 8px; }
.pp-file {
  position: relative; overflow: hidden;
  display: inline-flex; align-items: center; height: 30px; padding: 0 10px;
  border: 1px solid var(--line); border-radius: 8px; font-size: 12.5px; color: var(--ink2); cursor: pointer;
}
.pp-file input { position: absolute; inset: 0; opacity: 0; cursor: pointer; }
.pp-help { display: flex; flex-direction: column; gap: 6px; margin-top: 8px; }
.pp-help__box {
  border: 1px solid var(--line); border-radius: 8px; padding: 6px 10px; background: var(--surface-soft, transparent);
}
.pp-help__box summary {
  cursor: pointer; font-size: 12.5px; color: var(--ink2); font-weight: 600;
  display: flex; align-items: center; gap: 6px;
  list-style: none;
}
.pp-help__box summary::-webkit-details-marker { display: none; }
.pp-help__box .hp-ic { display: inline-flex; flex: none; color: var(--muted); transition: color 0.15s ease; }
.pp-help__box[open] .hp-ic { color: var(--brand-ink); }
.pp-help__box .hp-chev { display: inline-flex; flex: none; margin-left: auto; color: var(--faint); transition: transform 0.18s ease; }
.pp-help__box[open] .hp-chev { transform: rotate(90deg); }
@media (prefers-reduced-motion: reduce) {
  .pp-help__box .hp-ic, .pp-help__box .hp-chev { transition: none; }
}
.pp-search {
  width: 100%;
  height: 32px;
  padding: 0 10px;
  border: 1px solid var(--line);
  border-radius: 8px;
  background: var(--panel);
  color: var(--ink);
  font: inherit;
  font-size: 12.5px;
}
.pp-list { list-style: none; margin: 0; padding: 0; display: grid; gap: 4px; }
.pp-item {
  width: 100%;
  display: flex;
  align-items: center;
  justify-content: space-between;
  gap: 8px;
  padding: 7px 9px;
  border: 1px solid transparent;
  border-radius: 8px;
  background: none;
  color: var(--ink2);
  font: inherit;
  font-size: 12.5px;
  text-align: left;
  cursor: pointer;
}
.pp-item:hover {
  background: var(--surface-soft);
  border-color: var(--line-soft);
  color: var(--ink);
}
.pp-item__title { min-width: 0; overflow: hidden; text-overflow: ellipsis; white-space: nowrap; }
.pp-diff {
  flex: none;
  padding: 1px 6px;
  border: 1px solid var(--line);
  border-radius: 999px;
  font-size: 10.5px;
  color: var(--muted);
}
.pp-diff[data-diff='EASY'] { color: #1f8a5b; border-color: color-mix(in srgb, #1f8a5b 35%, var(--line)); }
.pp-diff[data-diff='MEDIUM'] { color: #b7791f; border-color: color-mix(in srgb, #b7791f 35%, var(--line)); }
.pp-diff[data-diff='HARD'] { color: #c0392f; border-color: color-mix(in srgb, #c0392f 35%, var(--line)); }
.pp-name { margin: 0; font-size: 14.5px; line-height: 1.45; color: var(--ink); }
.pp-meta { display: flex; flex-wrap: wrap; align-items: center; gap: 8px; }
.pp-limit { font-family: var(--font-mono); font-size: 11px; color: var(--faint); }
.pp-desc {
  font-size: 12.8px;
  line-height: 1.72;
  color: var(--ink2);
}
.pp-desc :deep(p) { margin: 0 0 0.7em; }
.pp-desc :deep(h1),
.pp-desc :deep(h2),
.pp-desc :deep(h3) {
  margin: 0.9em 0 0.5em;
  font-size: 13.2px;
  color: var(--ink);
}
.pp-desc :deep(ul) { margin: 0 0 0.7em; padding-left: 1.1em; }
.pp-desc :deep(li) { margin: 0.2em 0; }
.pp-desc :deep(code) {
  padding: 1px 4px;
  border-radius: 4px;
  background: var(--surface-soft);
  font-family: var(--font-mono);
  font-size: 11.8px;
}
.pp-desc :deep(pre) {
  margin: 0 0 0.7em;
  padding: 8px 10px;
  border-radius: 8px;
  background: color-mix(in srgb, var(--bg) 60%, var(--panel));
  overflow: auto;
}
.pp-desc :deep(pre code) { padding: 0; background: none; }
/* 参考答案只保留当前沙箱语言那一份，胶囊标签说明「为什么只有这一种」 */
.pp-desc :deep(.cp-cur-lang) {
  display: inline-block;
  margin: 2px 0 6px;
  padding: 1px 7px;
  border-radius: 999px;
  background: var(--brand-soft);
  font-size: 10.5px;
  font-weight: 600;
  letter-spacing: 0.04em;
  color: var(--brand-ink);
}
.pp-samples { display: flex; flex-direction: column; gap: 8px; margin-top: 2px; }
.pp-sample { padding: 8px 10px; border: 1px solid var(--line-soft); border-radius: 8px; }
.pp-sample__label { font-size: 11px; color: var(--faint); }
.pp-sample__row { display: flex; gap: 8px; margin-top: 4px; }
.pp-sample__key { flex: none; padding-top: 1px; font-size: 11px; color: var(--muted); }
.pp-sample__val {
  margin: 0;
  font-family: var(--font-mono);
  font-size: 11.5px;
  color: var(--ink2);
  white-space: pre-wrap;
  word-break: break-word;
}
.pp-hint { margin: 0; font-size: 12px; color: var(--muted); }
.pp-hint--err { color: var(--danger, #c0392f); }
/* 当前语言没有答案时的说明条（与题目页浮窗的 .hp-note 同一语义） */
.pp-note {
  margin: 0 0 6px;
  padding: 5px 8px;
  border-radius: 7px;
  background: var(--surface-soft);
  font-size: 11.5px;
  line-height: 1.6;
  color: var(--muted);
}
.pp-empty {
  display: flex;
  flex-direction: column;
  align-items: center;
  gap: 10px;
  padding: 26px 6px;
  text-align: center;
}
.pp-empty__mark {
  display: grid;
  place-items: center;
  width: 40px;
  height: 40px;
  border-radius: 12px;
  border: 1px solid color-mix(in srgb, var(--ink) 7%, transparent);
  background: color-mix(in srgb, var(--ink) 7%, transparent);
  color: color-mix(in srgb, var(--ink) 52%, transparent);
}
.pp-empty__text {
  margin: 0;
  max-width: 18em;
  font-size: 12.5px;
  line-height: 1.65;
  color: var(--muted);
}
.ctx-chip--problem { max-width: 52%; overflow: hidden; text-overflow: ellipsis; white-space: nowrap; }

.workspace {
  /* 题目栏定宽，代码区与对话区按 --editor-pct 分剩余宽度 */
  display: flex;
  align-items: stretch;
  min-height: 560px;
  /* 三栏标题栏的统一高度：只靠 padding + 内容撑高会让含 26px 工具按钮的 AI 栏
     比只放文字的代码栏高出 12px，三栏的横线就对不齐，所以高度写死一处 */
  --pane-head-h: 40px;
}
.editor-pane {
  min-width: 0;
  flex: 1 1 0;
  flex-grow: var(--editor-pct, 60);
  display: flex;
  flex-direction: column;
  min-height: 0;
}
/* 代码区标题栏：与左栏 .pp-head、右栏 .chat-head 同高同款（--pane-head-h + 1px 底线），
   三栏顶部因此有同一条水平线，代码第一行落在线的下方而不是「冒头」到线的上方 */
.code-head {
  flex: none;
  display: flex;
  align-items: center;
  justify-content: space-between;
  gap: 8px;
  height: var(--pane-head-h, 40px);
  padding: 0 12px;
  border-bottom: 1px solid var(--line);
}
.code-title { font-size: 12px; font-weight: 650; color: var(--ink2); }
.code-lang { font-size: 11.5px; color: var(--muted); }
/* 分隔手柄：默认一条细线 + 中间短抓手，悬停/拖动变品牌色 */
.pane-split {
  position: relative;
  flex: 0 0 9px;
  cursor: col-resize;
  touch-action: none;
  outline: none;
}
.pane-split::before {
  content: '';
  position: absolute;
  top: 0;
  bottom: 0;
  left: 50%;
  width: 1px;
  transform: translateX(-50%);
  /* 中线与左栏 .problem-pane 的 border-right 同一档细分隔线。
     原来用 var(--ink)：浅色下是一根贯穿全高的近黑线，把白窗户切成两半，
     比左右两栏的其它分隔线重得多。可拖动这件事交给抓手与悬停态表达，不靠一条黑线。 */
  background: var(--line);
  transition: width 0.14s ease, background 0.14s ease;
}
.pane-split::after {
  content: '';
  position: absolute;
  top: 50%;
  left: 50%;
  width: 3px;
  height: 22px;
  transform: translate(-50%, -50%);
  border-radius: 2px;
  /* 抓手比细线亮一档（正文色 22%）：线收细之后，这里还得看得出「能拖」 */
  background: color-mix(in srgb, var(--ink) 22%, transparent);
  transition: opacity 0.14s ease, background 0.14s ease;
}
.pane-split:hover::before,
.pane-split:focus-visible::before,
.workspace.is-splitting .pane-split::before {
  width: 2px;
  background: var(--brand);
}
.pane-split:hover::after,
.pane-split:focus-visible::after,
.workspace.is-splitting .pane-split::after {
  opacity: 1;
  background: var(--brand);
}
.workspace.is-splitting { user-select: none; }
.monaco-host { flex: 1 1 auto; min-height: 360px; }
.io-pane {
  display: flex;
  flex-direction: column;
  flex: 1 1 0;
  flex-grow: calc(100 - var(--editor-pct, 60));
  min-width: 280px;
  /* 不再整块留 12px：头部要贴住窗口边缘，才能和左栏「题目」、中栏「代码」的下边线连成一条 */
  padding: 0;
  background: transparent;
  min-height: 0;
}
.io-block { display: flex; flex-direction: column; gap: 8px; min-height: 0; flex: 1; }
.linkish {
  border: 0;
  background: transparent;
  color: var(--muted);
  font-size: 12px;
  cursor: pointer;
}
.linkish:hover { color: var(--ink); }

/* —— AI 对话面板：标题栏 + 居中空态 + 底部输入卡（参照独立聊天窗口） —— */
.chat-block { gap: 10px; }
.chat-head {
  flex: none;
  display: flex;
  align-items: center;
  justify-content: space-between;
  gap: 8px;
  /* 与 .pp-head / .code-head 同高：高度由 --pane-head-h 统一给定，
     内含 26px 工具按钮也不会把这条线顶低 */
  height: var(--pane-head-h, 40px);
  padding: 0 12px;
  border-bottom: 1px solid var(--line);
}
.chat-title {
  font-size: 12px;
  font-weight: 650;
  letter-spacing: 0.01em;
  color: var(--ink2);
}
.chat-tool {
  display: inline-flex;
  align-items: center;
  justify-content: center;
  width: 26px;
  height: 26px;
  border: 0;
  border-radius: 7px;
  background: transparent;
  color: var(--muted);
  cursor: pointer;
}
.chat-tool:hover { background: var(--surface-soft); color: var(--ink); }
/* 头部动作组：26px 按钮 + 2px 间距，和「题目」「代码」栏的标题行同高 */
.chat-acts {
  display: flex;
  align-items: center;
  gap: 2px;
  margin-left: auto;
  flex: none;
}
.chat-sep {
  flex: none;
  width: 1px;
  height: 14px;
  margin: 0 4px;
  background: var(--line);
}
/* 没有当前会话时仍要能聚焦、能出 tooltip，所以用 aria-disabled 而不是原生 disabled */
.chat-tool[aria-disabled='true'],
.chat-tool[aria-disabled='true']:hover {
  background: transparent;
  color: var(--faint);
  cursor: default;
}
.chat-tool.is-open,
.chat-tool.is-open:hover {
  background: var(--surface-soft);
  color: var(--ink);
}
.chat-list {
  flex: 1;
  min-height: 180px;
  overflow: auto;
  padding: 12px 12px 4px;
  display: flex;
  flex-direction: column;
  gap: 10px;
}
.chat-list.is-empty { justify-content: center; }
.chat-empty {
  display: flex;
  flex-direction: column;
  align-items: center;
  gap: 12px;
  padding: 8px 12px;
  text-align: center;
}
/* 空态徽记：44px 圆角方块 + 描边六芒星，做成 app-icon 的样子 */
.chat-empty__mark {
  display: grid;
  place-items: center;
  width: 44px;
  height: 44px;
  border-radius: 14px;
  border: 1px solid color-mix(in srgb, var(--ink) 7%, transparent);
  background: color-mix(in srgb, var(--ink) 7%, transparent);
  box-shadow: inset 0 1px 0 color-mix(in srgb, #fff 7%, transparent);
  color: color-mix(in srgb, var(--ink) 56%, transparent);
}
.chat-empty__text {
  margin: 0;
  max-width: 22em;
  font-size: 12.5px;
  line-height: 1.7;
  color: var(--muted);
}
.chat-bubble {
  max-width: 92%;
  padding: 9px 12px;
  border-radius: 12px;
  font-size: 12.5px;
  line-height: 1.6;
  white-space: pre-wrap;
  word-break: break-word;
}
.chat-bubble p { margin: 0; }
.chat-bubble.is-user {
  align-self: flex-end;
  background: color-mix(in srgb, var(--brand) 15%, var(--panel));
  color: var(--ink);
  border-bottom-right-radius: 5px;
}
.chat-bubble.is-ai {
  align-self: flex-start;
  padding-left: 2px;
  background: transparent;
  color: var(--ink2);
}
/* 深色下面板本身就很暗，15% 品牌色几乎看不出边界，提到 30%；混色目标用 transparent
   （不是 --panel）——右栏已经是玻璃，混不透明底会变成一块实心蓝卡。 */
html[data-theme='dark'] .chat-bubble.is-user {
  background: color-mix(in srgb, var(--brand) 32%, transparent);
}
.chat-bubble.is-pending { color: var(--muted); }
.chat-tag {
  display: inline-block;
  margin-top: 6px;
  font-size: 10.5px;
  color: var(--faint);
}
.chat-composer {
  display: flex;
  flex-direction: column;
  gap: 8px;
  /* 左右 12px + 贴底 12px：原先由 .io-pane 的 padding 提供，现在头部要贴边，改由输入卡自己留 */
  margin: 0 12px 12px;
  padding: 10px;
  border: 1px solid var(--line);
  border-radius: 16px;
  background: var(--panel);
  transition: border-color 0.16s ease, box-shadow 0.16s ease;
}
.chat-composer:focus-within {
  border-color: color-mix(in srgb, var(--brand) 45%, var(--line));
  box-shadow: 0 0 0 3px color-mix(in srgb, var(--brand) 12%, transparent);
}
.chat-ctx {
  display: flex;
  flex-wrap: wrap;
  gap: 6px;
}
.ctx-chip {
  display: inline-flex;
  align-items: center;
  gap: 5px;
  height: 22px;
  padding: 0 8px;
  border-radius: 7px;
  background: var(--surface-soft);
  color: var(--muted);
  font-size: 11px;
  white-space: nowrap;
}
.chat-composer textarea {
  width: 100%;
  min-height: 46px;
  max-height: 168px;
  padding: 2px 2px 0;
  border: 0;
  background: transparent;
  color: var(--ink);
  font: inherit;
  font-size: 12.5px;
  line-height: 1.6;
  resize: none;
  outline: none;
  field-sizing: content;
}
.chat-composer textarea::placeholder { color: var(--faint); }
.chat-bar {
  display: flex;
  align-items: center;
  gap: 8px;
  min-width: 0;
}
.chat-tool-text {
  display: inline-flex;
  align-items: center;
  gap: 5px;
  height: 26px;
  padding: 0 8px;
  border: 1px solid var(--line);
  border-radius: 8px;
  background: transparent;
  color: var(--muted);
  font-size: 11.5px;
  cursor: pointer;
}
.chat-tool-text:hover:not(:disabled) {
  color: var(--ink);
  border-color: color-mix(in srgb, var(--brand) 35%, var(--line));
}
.chat-tool-text:disabled { opacity: 0.5; cursor: default; }
.chat-tip {
  flex: 1 1 auto;
  min-width: 0;
  overflow: hidden;
  text-overflow: ellipsis;
  white-space: nowrap;
  font-size: 11px;
  color: var(--faint);
}
.chat-model-wrap {
  position: relative;
  margin-left: auto;
  flex: 0 1 auto;
  min-width: 0;
  max-width: 58%;
}
.chat-model {
  width: 100%;
  display: inline-flex;
  align-items: center;
  gap: 5px;
  min-width: 0;
  padding: 4px 6px;
  border: 0;
  border-radius: 8px;
  background: transparent;
  color: var(--muted);
  font: inherit;
  font-size: 11.5px;
  cursor: pointer;
}
.chat-model:hover { background: var(--surface-soft); color: var(--ink); }
.chat-model__label {
  overflow: hidden;
  text-overflow: ellipsis;
  white-space: nowrap;
}
.chat-model-menu {
  position: absolute;
  right: 0; bottom: calc(100% + 6px);
  z-index: 40;
  min-width: 200px; max-width: 280px;
  padding: 6px;
  border: 1px solid var(--line);
  border-radius: 10px;
  background: var(--panel);
  box-shadow: var(--shadow-lg, 0 10px 30px rgba(0,0,0,.18));
  display: flex; flex-direction: column; gap: 2px;
}
.chat-model-opt {
  display: flex; align-items: center; gap: 8px;
  width: 100%; padding: 7px 8px; border: 0; border-radius: 8px;
  background: transparent; color: var(--ink); font: inherit; font-size: 12.5px;
  text-align: left; cursor: pointer;
}
.chat-model-opt:hover, .chat-model-opt.on { background: var(--surface-soft); }
.chat-model-opt--settings { margin-top: 4px; border-top: 1px solid var(--line-soft); border-radius: 0 0 8px 8px; color: var(--muted); }
.chat-model-empty { margin: 4px 8px; font-size: 12px; color: var(--faint); }
.chat-send {
  flex: 0 0 auto;
  display: inline-flex;
  align-items: center;
  justify-content: center;
  width: 30px;
  height: 30px;
  border: 0;
  border-radius: 999px;
  background: var(--brand);
  color: #fff;
  cursor: pointer;
  transition: opacity 0.16s ease, transform 0.12s ease;
}
.chat-send:hover:not(:disabled) { transform: translateY(-1px); }
.chat-send:disabled {
  background: var(--surface-soft);
  color: var(--faint);
  cursor: default;
}
.chat-send.is-busy { opacity: 0.65; }
.chat-err {
  margin: 0 12px 12px;
  font-size: 12px;
  color: var(--danger, #c0392f);
}
/* 截断提示：常驻在消息流顶部，读起来像一条系统注记而不是一条对话 */
.chat-dropped {
  margin: 0 0 2px;
  font-size: 11px;
  line-height: 1.5;
  color: var(--muted);
  text-align: center;
}
/* 撤销条：留在文档流里，永不覆盖内容。34px 是固定高度，
   flex:none 必须写——父级是 flex column，漏了会被压扁。
   用 5% ink 平涂而不是玻璃：它不浮在任何东西上，blur + 阴影是在解决一个
   已经不存在的问题（那是「sticky 浮在气泡上」时代的设计），而且实底压在浮层玻璃上
   会「挖空」一块。平涂让主区与浮层两份**外观完全一致**，不需要例外分支。 */
.chat-undo {
  position: relative;
  flex: none;
  display: flex;
  align-items: center;
  gap: 8px;
  height: 34px;
  margin: 0 12px;
  padding: 0 8px 0 12px;
  overflow: hidden;
  border: 1px solid var(--line);
  border-radius: 10px;
  background: color-mix(in srgb, var(--ink) 5%, transparent);
}
/* 浮层内那份只差一个外边距：面板已有 4px padding，上边留 4px 与列表分开 */
.chat-undo.is-in-flyout { margin: 4px 0 0; }
/* 浮层打开时主区那份离场，否则列表下方会永久空出 44px。
   用 display:none 之所以正确，是因为倒计时进度由 animationDelay 每次渲染现算；
   若把 undoElapsedMs 改成 computed，这里会退化成「从满格开始跑」。 */
.chat-undo.is-behind { display: none; }
.chat-undo__text {
  flex: 1 1 auto;
  min-width: 0;
  overflow: hidden;
  text-overflow: ellipsis;
  white-space: nowrap;
  font-size: 12px;
  color: var(--ink2);
}
.chat-undo__btn {
  flex: none;
  height: 26px;
  padding: 0 6px;
  border: 0;
  border-radius: 6px;
  background: none;
  color: var(--brand-ink);
  font: inherit;
  font-size: 11.5px;
  font-weight: 650;
  cursor: pointer;
}
.chat-undo__btn:hover { background: color-mix(in srgb, var(--brand) 10%, transparent); }
/* 倒计时线做成真实子元素而不是 ::after：内联 animation-delay 作用不到伪元素上，
   伪元素永远从满格开跑，等于倒计时在撒谎。 */
.chat-undo__track {
  position: absolute;
  left: 0;
  right: 0;
  bottom: 0;
  height: 2px;
  background: var(--brand);
  opacity: 0.55;
  transform-origin: left;
  animation: undo-run 6s linear forwards;
}
@keyframes undo-run {
  from { transform: scaleX(1); }
  to { transform: scaleX(0); }
}
/* 减弱动效时保留一条静态满格线：它在这里的语义是「仍可撤销」的标记，不是倒计时 */
@media (prefers-reduced-motion: reduce) {
  .chat-undo__track { animation: none; transform: none; }
}
.chat-warn {
  margin: 0 12px 12px;
  font-size: 11.5px;
  color: var(--muted);
}

/* —— 历史会话浮层：teleport 到 body + fixed，浮层档玻璃 —— */
.chat-hist {
  position: fixed;
  z-index: 90;
  display: flex;
  flex-direction: column;
  padding: 4px;
  width: min(280px, calc(100vw - 24px));
  max-height: min(320px, 58vh);
  /* 外壳不滚、只有列表滚：撤销条与 footer 才能天然固定在底部 */
  overflow: hidden;
  border: 1px solid var(--glass-hairline);
  border-radius: 12px;
  background: var(--glass-flyout-bg);
  -webkit-backdrop-filter: var(--glass-blur-flyout);
  backdrop-filter: var(--glass-blur-flyout);
  box-shadow: var(--glass-elev-2);
  animation: chat-hist-in 120ms var(--ease);
}
/* 浮层本身只在「没有任何会话项」时接焦点，别为了它画一圈焦点环 */
.chat-hist:focus { outline: none; }
@keyframes chat-hist-in {
  from { opacity: 0; transform: translateY(-4px); }
  to { opacity: 1; transform: none; }
}
.chat-hist__scroll {
  flex: 1 1 auto;
  min-height: 0;
  overflow: auto;
  overscroll-behavior: contain;
}
.chat-hist__group {
  margin: 0;
  padding: 6px 8px 2px;
  font-size: 10.5px;
  font-weight: 600;
  letter-spacing: 0.06em;
  color: var(--muted);
}
/* 只有一组时不渲染组标题，第二组开始才用分隔线断开 */
.chat-hist__group:not(:first-child) {
  margin-top: 4px;
  padding-top: 8px;
  border-top: 1px solid var(--line);
}
.chat-hist__list {
  display: flex;
  flex-direction: column;
  gap: 1px;
}
.chat-hist__item {
  position: relative;
  display: flex;
  align-items: stretch;
  border-radius: 8px;
  color: var(--ink2);
  transition: background-color 120ms var(--ease);
}
.chat-hist__item:hover { background: color-mix(in srgb, var(--ink) 5%, transparent); }
.chat-hist__item.is-active { background: var(--brand-soft); }
.chat-hist__main {
  flex: 1 1 auto;
  min-width: 0;
  display: flex;
  flex-direction: column;
  justify-content: center;
  gap: 1px;
  /* 行高写死 42px：两行文字各自的 line-height 加起来刚好落在里面，
     比「42px 高 + 6px 上下内边距」稳妥，不会因为字体回退把第二行挤出去 */
  height: 42px;
  /* 右内边距给行内删除按钮让位：32 = 命中区 24 + right 2 + 6 余量，
     否则 13px 图标会压住标题的省略号 */
  padding: 0 32px 0 8px;
  border: 0;
  border-radius: 8px;
  background: none;
  font: inherit;
  color: inherit;
  text-align: left;
  cursor: pointer;
}
.chat-hist__main:focus-visible {
  outline: 2px solid var(--brand-ink);
  outline-offset: -2px;
}
.chat-hist__title {
  overflow: hidden;
  text-overflow: ellipsis;
  white-space: nowrap;
  font-size: 12.5px;
  line-height: 1.3;
  font-weight: 600;
  color: var(--ink);
}
.chat-hist__item.is-active .chat-hist__title { color: var(--brand-ink); }
.chat-hist__meta {
  display: flex;
  align-items: center;
  gap: 5px;
  font-size: 11px;
  line-height: 1.25;
  color: var(--muted);
  font-variant-numeric: tabular-nums;
}
/* 当前项底色是 --brand-soft，meta 再留在 --muted 会发灰，抬一档到 --ink2 */
.chat-hist__item.is-active .chat-hist__meta { color: var(--ink2); }
.chat-hist__dot {
  flex: none;
  width: 5px;
  height: 5px;
  border-radius: 999px;
  background: var(--brand);
  animation: chat-hist-pulse 1.2s ease-in-out infinite;
}
@keyframes chat-hist-pulse {
  50% { opacity: 0.35; }
}
.chat-hist__del {
  position: absolute;
  top: 50%;
  right: 2px;
  transform: translateY(-50%);
  display: grid;
  place-items: center;
  width: 22px;
  height: 22px;
  border: 0;
  border-radius: 6px;
  background: transparent;
  color: var(--faint);
  cursor: pointer;
  opacity: 0;
  /* 隐藏时不能只靠 opacity：条目右缘是鼠标横移的必经路径，
     不可见但可点会导致「叉号还没出现，会话就没了」 */
  pointer-events: none;
  transition: opacity 120ms var(--ease), color 120ms var(--ease);
}
/* 视觉盒 22×22，命中区外扩到 24×24（WCAG 2.2 · 2.5.8） */
.chat-hist__del::before {
  content: '';
  position: absolute;
  inset: -1px;
  border-radius: 7px;
}
/* 删除按钮默认藏起来：列表读起来才是一列标题，而不是一列叉号 */
.chat-hist__item:hover .chat-hist__del,
.chat-hist__item:focus-within .chat-hist__del {
  opacity: 1;
  pointer-events: auto;
}
.chat-hist__del:hover {
  color: var(--danger, #c0392f);
  background: color-mix(in srgb, var(--ink) 8%, transparent);
}
@media (hover: none) {
  /* 触摸设备没有 hover：必须同时给 pointer-events，否则按钮永远点不动 */
  .chat-hist__del {
    opacity: 1;
    pointer-events: auto;
  }
}
.chat-hist__empty {
  margin: 0;
  padding: 22px 0;
  text-align: center;
  font-size: 12px;
  color: var(--muted);
}
.chat-hist__foot {
  flex: none;
  display: flex;
  justify-content: flex-end;
  align-items: center;
  margin-top: 4px;
  padding-top: 6px;
  border-top: 1px solid var(--line);
}
.chat-hist__clear {
  padding: 2px 8px;
  border: 0;
  border-radius: 6px;
  background: none;
  color: var(--muted);
  font: inherit;
  font-size: 11.5px;
  cursor: pointer;
}
.chat-hist__clear:hover {
  color: var(--ink);
  background: color-mix(in srgb, var(--ink) 6%, transparent);
}
.chat-hist__hint {
  flex: none;
  margin: 0;
  padding: 4px 8px 2px;
  font-size: 10.5px;
  color: var(--muted);
}
@media (prefers-reduced-motion: reduce) {
  .chat-hist { animation: none; }
  .chat-hist__dot { animation: none; }
}
.verdict {
  font-size: 11.5px;
  font-weight: 700;
  padding: 2px 8px;
  border-radius: 999px;
  background: var(--surface-soft);
  color: var(--muted);
}
.verdict[data-v='OK'],
.verdict[data-v='AC'] {
  background: color-mix(in srgb, #1f8a5b 16%, var(--panel));
  color: #1f8a5b;
}
.verdict[data-v='CE'],
.verdict[data-v='RE'],
.verdict[data-v='TLE'],
.verdict[data-v='SYSTEM_ERROR'] {
  background: color-mix(in srgb, #c0392f 14%, var(--panel));
  color: #c0392f;
}

/* 输出窗：浅色下还是原来的实底（--panel + --line + shadow-lg），
   玻璃只给深色主题（见文末 html[data-theme="dark"] 覆盖块）。
   不要在这里写 --glass-* 令牌 —— 那会让浅色也跟着换阴影与边框色。 */
.out-win {
  position: fixed;
  z-index: 220;
  display: flex;
  flex-direction: column;
  overflow: hidden;
  border: 1px solid var(--line);
  border-radius: 14px;
  background: var(--panel);
  color: var(--ink);
  box-shadow: var(--shadow-lg), 0 20px 48px -28px rgba(10, 12, 20, 0.5);
  min-width: 280px;
  min-height: 160px;
}
.out-win.is-dragging,
.out-win.is-resizing { user-select: none; }
.out-win__head {
  flex: none;
  display: flex;
  align-items: center;
  justify-content: space-between;
  gap: 10px;
  padding: 10px 10px 10px 14px;
  border-bottom: 1px solid var(--line);
  cursor: grab;
  user-select: none;
}
.out-win.is-dragging .out-win__head { cursor: grabbing; }
.out-win__title {
  display: inline-flex;
  align-items: center;
  gap: 8px;
  font-size: 13.5px;
  font-weight: 650;
}
.out-win__busy { font-size: 12px; color: var(--muted); font-weight: 500; }
.out-win__actions {
  display: inline-flex;
  align-items: center;
  gap: 4px;
}
.out-win__clear {
  height: 28px;
  padding: 0 8px;
  border: 1px solid transparent;
  border-radius: 8px;
  background: transparent;
  color: var(--muted);
  font-size: 12px;
  cursor: pointer;
}
.out-win__clear:hover,
.out-win__close:hover {
  background: var(--surface-chip);
  color: var(--ink);
  border-color: var(--line);
}
.out-win__close {
  width: 28px;
  height: 28px;
  border: 1px solid transparent;
  border-radius: 8px;
  background: transparent;
  color: var(--muted);
  display: grid;
  place-items: center;
  cursor: pointer;
}
.out-win__body {
  flex: 1;
  min-height: 0;
  margin: 0;
  padding: 12px 14px;
  overflow: auto;
  font: 12.5px/1.55 IBM Plex Mono, ui-monospace, monospace;
  white-space: pre-wrap;
  word-break: break-word;
  color: var(--ink2);
  background: color-mix(in srgb, var(--bg) 45%, var(--panel));
}
.out-win__body.err { color: var(--danger, #c0392f); }
.out-edge {
  position: absolute;
  z-index: 3;
  touch-action: none;
}
.out-edge--n,
.out-edge--s {
  left: 10px;
  right: 10px;
  height: 8px;
}
.out-edge--e,
.out-edge--w {
  top: 10px;
  bottom: 10px;
  width: 8px;
}
.out-edge--n { top: -3px; cursor: ns-resize; }
.out-edge--s { bottom: -3px; cursor: ns-resize; }
.out-edge--e { right: -3px; cursor: ew-resize; }
.out-edge--w { left: -3px; cursor: ew-resize; }
.out-edge--ne,
.out-edge--nw,
.out-edge--se,
.out-edge--sw {
  width: 14px;
  height: 14px;
}
.out-edge--ne { top: -4px; right: -4px; cursor: nesw-resize; }
.out-edge--nw { top: -4px; left: -4px; cursor: nwse-resize; }
.out-edge--se { bottom: -4px; right: -4px; cursor: nwse-resize; }
.out-edge--sw { bottom: -4px; left: -4px; cursor: nesw-resize; }

/* —— 仅深色：窗口抬半档 + 再透一档，内部不再铺实底 ——
   与 LessonView 的 .cp-window 同一套做法：
   ① 窗口档原本跟页面几乎同亮度（0a0f18 vs 04060b），叠在近黑的编辑器上分不出边界，
      掺 5% 白把它抬成一块"浮起来的石板"，细边才立得住；
   ② alpha 再乘 0.74（默认 0.88×0.74≈0.65），背后编辑器作为一层氛围透上来。
      用乘法而不是写死值，设置里的「窗口」滑块才继续线性生效（拖到 100% 回到实底）。
   浅色主题刻意不跟：那块白底浮窗本来就有层次，套玻璃只会变灰。 */
html[data-theme="dark"] .out-win {
  background-color: color-mix(in srgb, #fff 5%, color-mix(in srgb, var(--glass-window-bg) 74%, transparent));
  background-image: linear-gradient(180deg, rgba(255, 255, 255, 0.05), rgba(255, 255, 255, 0) 42%);
  border-color: rgba(255, 255, 255, 0.14);
  -webkit-backdrop-filter: var(--glass-blur-window);
  backdrop-filter: var(--glass-blur-window);
  box-shadow: var(--glass-elev-3);
}
html[data-theme="dark"] .out-win__head {
  border-bottom-color: var(--glass-hairline);
}

/* —— 仅深色：整窗一层玻璃 ——
   三栏本来各画各的底：右栏单独抬 2.2% 白，左栏与代码区只靠 .sandbox 那块玻璃，
   于是窗体中间凭空多出一条纵向色差，看起来像"一块玻璃旁边贴了一块更亮的板"。
   现在把抬白与顶部斜光提到整窗 ::before 上，三栏共用同一张面，只剩 hairline 分栏。
   仍取 2.4% 白：右栏原来就是这一档，左、中两栏追平它，而不是把右栏压暗。
   注意：不是给 .sandbox 自己加 background —— 那层会被 ::before 的底色盖掉（见上方合成顺序）。 */
html[data-theme="dark"] .sandbox::before {
  background-color: color-mix(in srgb, #fff 2.4%, color-mix(in srgb, var(--panel) calc(var(--glass-window-alpha, 0.88) * 100%), transparent));
  /* 斜光铺满整窗、22% 处收尽；只铺 40px 标题栏会在标题栏下沿留一条硬边（输出窗踩过） */
  background-image: linear-gradient(180deg, rgba(255, 255, 255, 0.035), rgba(255, 255, 255, 0) 22%);
}
/* 栏内横向细线：--line 只有 8% 白，压在抬亮后的玻璃上会整条消失 */
html[data-theme="dark"] .runbar,
html[data-theme="dark"] .pp-head,
html[data-theme="dark"] .code-head {
  border-bottom-color: var(--glass-hairline);
}
/* 分隔线：整窗一块玻璃之后，贯穿全高的亮线会把窗体切两半。
   静息降到 hairline（位置仍可辨），悬停 / 拖动才亮成品牌色，交互提示不丢。
   抓手（::after）沿用基线的 22% 正文色，不在这里跟细线一起压暗。 */
html[data-theme="dark"] .pane-split::before {
  background: var(--glass-hairline);
}
html[data-theme="dark"] .pane-split:hover::before,
html[data-theme="dark"] .pane-split:focus-visible::before,
html[data-theme="dark"] .workspace.is-splitting .pane-split::before,
html[data-theme="dark"] .pane-split:hover::after,
html[data-theme="dark"] .pane-split:focus-visible::after,
html[data-theme="dark"] .workspace.is-splitting .pane-split::after {
  background: var(--brand);
}
/* 工具栏控件：--surface-input 是实底 #0c1119，比抬亮后的窗口更黑，
   一排压上去就是几块"挖空的黑片"。换成半透明白 + hairline，与对话栏输入卡同一套层级。
   这是叠加色不是第二层玻璃——父级已经模糊过，不再加 backdrop-filter。 */
html[data-theme="dark"] .sandbox .btn.ghost,
html[data-theme="dark"] .sandbox .stdin-inline,
html[data-theme="dark"] .sandbox .pp-search,
html[data-theme="dark"] .sandbox :deep(.sel) {
  background-color: rgba(255, 255, 255, 0.045);
  border-color: var(--glass-hairline);
  box-shadow: inset 0 1px 0 rgba(255, 255, 255, 0.05);
}
html[data-theme="dark"] .sandbox .btn.ghost:hover,
html[data-theme="dark"] .sandbox .pp-item:hover,
html[data-theme="dark"] .sandbox :deep(.sel:hover:not(:disabled)),
html[data-theme="dark"] .sandbox :deep(.sel.is-open) {
  background-color: rgba(255, 255, 255, 0.07);
  border-color: rgba(255, 255, 255, 0.16);
}
html[data-theme="dark"] .chat-head { border-bottom-color: var(--glass-hairline); }
html[data-theme="dark"] .chat-sep { background: var(--glass-hairline); }
html[data-theme="dark"] .chat-tool:hover,
html[data-theme="dark"] .chat-model:hover { background: rgba(255, 255, 255, 0.07); }
html[data-theme="dark"] .chat-tool.is-open,
html[data-theme="dark"] .chat-tool.is-open:hover { background: rgba(255, 255, 255, 0.09); }
html[data-theme="dark"] .chat-composer {
  /* 输入卡是这一栏里面积最大的实底，它一变玻璃整栏的通透感就出来了 */
  background: rgba(255, 255, 255, 0.045);
  border-color: var(--glass-hairline);
  box-shadow: inset 0 1px 0 rgba(255, 255, 255, 0.05);
}
html[data-theme="dark"] .ctx-chip { background: rgba(255, 255, 255, 0.05); }
html[data-theme="dark"] .chat-tool-text { border-color: var(--glass-hairline); }
html[data-theme="dark"] .out-win__body {
  /* 终端区不能铺实底（哪怕是半透明黑）：近黑编辑器本来就透不出多少东西，再压一层就整块
     退回成原来那块黑板。要的"凹"只靠顶部一道内阴影，与标题栏那条 hairline 呼应。 */
  background: transparent;
  box-shadow: inset 0 1px 0 rgba(0, 0, 0, 0.22);
}
html[data-theme="dark"] .out-win__clear:hover,
html[data-theme="dark"] .out-win__close:hover {
  /* --surface-chip 在深色下是实底，贴在玻璃上会变成一小块板 */
  background: rgba(255, 255, 255, 0.07);
  border-color: var(--glass-hairline);
}

/* 系统开启「降低透明度」时，上面那条 color-mix(… 74%, transparent) 会把令牌层已经降级过的
   实底再稀释一次，所以这里必须拉回实底 —— 降级优先于透明（与 main.css 同一条约定）。 */
@media (prefers-reduced-transparency: reduce) {
  html[data-theme="dark"] .out-win {
    background-color: var(--surface-muted);
    background-image: none;
    border-color: var(--line);
  }
  html[data-theme="dark"] .out-win__body {
    background: transparent;
  }
  /* 整窗玻璃同理：.sandbox::before 走的是 --panel + 滑杆α，不是 --glass-window-bg，
     令牌层的降级管不到它，必须在这里单独拉回实底并撤掉模糊。 */
  html[data-theme="dark"] .sandbox::before {
    background-color: var(--surface-muted);
    background-image: none;
    -webkit-backdrop-filter: none;
    backdrop-filter: none;
  }
  /* 半透明白的控件在实底上会更糊，给回实色 */
  html[data-theme="dark"] .sandbox .btn.ghost,
  html[data-theme="dark"] .sandbox .stdin-inline,
  html[data-theme="dark"] .sandbox .pp-search,
  html[data-theme="dark"] .sandbox :deep(.sel) {
    background-color: var(--surface-input);
    border-color: var(--line);
  }
  /* 输入卡同理：4.5% 白叠在实底上只剩一层洗不掉的灰，回落到与工具栏同一档实底 */
  html[data-theme="dark"] .chat-composer {
    background: var(--surface-input);
    border-color: var(--line);
    box-shadow: none;
  }
}
.chat-empty :deep(a),
.chat-setup {
  color: var(--brand);
  text-decoration: none;
}
.chat-empty :deep(a):hover,
.chat-setup:hover { text-decoration: underline; }

@media (max-width: 1180px) {
  /* 中等宽度先收题目标题栏，给代码区留够行宽 */
  .problem-pane { flex-basis: 252px; }
}

@media (max-width: 900px) {
  /* 单列堆叠：题目 → 代码 → 对话，没有可拖的分界，直接收起手柄与抓手 */
  .workspace { flex-direction: column; }
  .problem-pane {
    flex: none;
    max-height: 260px;
    border-right: 0;
    border-bottom: 1px solid var(--line);
  }
  .editor-pane { flex: none; border-bottom: 1px solid var(--line); }
  .pane-split { display: none; }
  .io-pane { flex: none; min-width: 0; }
  .submit { margin-left: 0; }
  .stdin-inline { max-width: none; }
}
</style>
