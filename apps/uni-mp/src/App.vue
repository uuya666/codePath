<script setup lang="ts">
import { onLaunch } from '@dcloudio/uni-app'
onLaunch(() => {
  console.log('CodePath uni-mp launch')
})
</script>

<style>
/* ============================================================
   设计基准：与 Web 端 apps/web/src/styles/main.css 同一套令牌
   底色 #fbfbfd / 墨色 #0d1017 / 细线 #e8eaf0 / 卡片 12px 圆角、静置无阴影
   控件 9px 圆角（移动端统一放大到 44px 触控高度）
   字号 / 圆角 / 控件尺寸用 px 固定，栅格与内距用 rpx 随屏宽缩放
   ============================================================ */
page {
  --bg: #fbfbfd;
  --panel: #ffffff;
  --ink: #0d1017;
  --ink2: #39404e;
  --muted: #6a7180;
  --faint: #8d94a3;
  --line: #e8eaf0;
  --line-soft: #f1f3f7;
  --brand: #1677ff;
  --brand-ink: #0958d9;
  --brand-soft: #eef2fe;
  --ok: #1f8a5b;
  --warn: #b8730d;
  --danger: #c0392f;
  --violet: #7268d8;
  --cyan: #38a5b8;

  --radius: 12px;
  --radius-sm: 9px;
  --ease: cubic-bezier(0.2, 0.7, 0.3, 1);
  --gutter: 36rpx;

  --font-mono: "SF Mono", ui-monospace, Menlo, Consolas, monospace;

  background: var(--bg);
  color: var(--ink);
  font-family: -apple-system, BlinkMacSystemFont, "PingFang SC", "Hiragino Sans GB", "Microsoft YaHei", sans-serif;
  font-size: 14px;
  line-height: 1.6;
}

view, text, navigator, button, input, textarea, label, scroll-view, picker {
  box-sizing: border-box;
}

/* 小程序 button 默认带边框、内距与伪元素边框，统一抹平后交给 .btn */
button {
  margin: 0;
  padding: 0;
  background: transparent;
  border: 0;
  border-radius: 0;
  font: inherit;
  line-height: normal;
  overflow: visible;
}
button::after { border: 0; }

/* —— 页面外壳：与 Web .page / .page-head 同栅格 —— */
.page {
  padding: 20px var(--gutter) 32px;
  padding-bottom: calc(32px + constant(safe-area-inset-bottom));
  padding-bottom: calc(32px + env(safe-area-inset-bottom));
}

.page-head {
  display: flex;
  align-items: flex-end;
  justify-content: space-between;
  gap: 12px;
  margin-bottom: 18px;
}
.page-head__main { flex: 1; min-width: 0; }
.page-title {
  font-size: 23px;
  line-height: 1.2;
  font-weight: 700;
  letter-spacing: -0.7px;
  color: var(--ink);
}
.page-sub {
  margin-top: 8px;
  font-size: 13px;
  line-height: 1.7;
  color: var(--muted);
}

.eyebrow {
  display: inline-flex;
  align-items: center;
  gap: 6px;
  height: 24px;
  padding: 0 10px 0 8px;
  margin-bottom: 10px;
  border: 1px solid var(--line);
  border-radius: 999px;
  background: #fff;
  font-size: 11.5px;
  color: var(--ink2);
  white-space: nowrap;
}
.eyebrow__pip {
  width: 6px;
  height: 6px;
  border-radius: 50%;
  background: linear-gradient(135deg, var(--violet), var(--cyan));
}
.eyebrow__num { font-family: var(--font-mono); font-weight: 600; color: var(--ink); }

.section-head {
  display: flex;
  align-items: baseline;
  justify-content: space-between;
  gap: 12px;
  margin: 24px 0 12px;
}
.section-head:first-child { margin-top: 0; }
.section-title {
  font-size: 16px;
  font-weight: 700;
  letter-spacing: -0.3px;
  color: var(--ink);
}
.section-note { font-size: 12.5px; color: var(--faint); }

/* —— 文本工具 —— */
.mono { font-family: var(--font-mono); }
.muted { color: var(--muted); }
.faint { color: var(--faint); }
.ink2 { color: var(--ink2); }
.err { color: var(--danger); }
.ok { color: var(--ok); }
.linkish { color: var(--brand-ink); font-weight: 500; }
.clamp2 {
  display: -webkit-box;
  -webkit-line-clamp: 2;
  -webkit-box-orient: vertical;
  overflow: hidden;
}

/* —— 卡片：与 Web .panel 一致，静置只有 1px 细线，无投影 —— */
.card {
  background: var(--panel);
  border: 1px solid var(--line);
  border-radius: var(--radius);
  padding: 16px;
}
.card--press { border-color: #d8dce6; background: #fcfcfe; }
.card__title {
  font-size: 15px;
  font-weight: 600;
  letter-spacing: -0.2px;
  color: var(--ink);
  line-height: 1.45;
}
.card__desc {
  margin-top: 5px;
  font-size: 12.8px;
  line-height: 1.66;
  color: var(--muted);
}
.card__foot {
  display: flex;
  align-items: center;
  gap: 8px;
  margin: 12px -16px -16px;
  padding: 10px 16px;
  border-top: 1px solid var(--line-soft);
  font-size: 11.5px;
  color: var(--muted);
}

.list { display: flex; flex-direction: column; gap: 10px; }

/* —— 按钮：墨色主按钮，44px 触控高度 —— */
.btn {
  display: flex;
  align-items: center;
  justify-content: center;
  gap: 6px;
  height: 44px;
  padding: 0 18px;
  border: 1px solid var(--ink);
  border-radius: var(--radius-sm);
  background: var(--ink);
  color: #fff;
  font-size: 14px;
  font-weight: 600;
  line-height: 1;
  transition: background 180ms var(--ease), border-color 180ms var(--ease), transform 180ms var(--ease);
}
.btn--press { background: #22262f; border-color: #22262f; }
.btn--ghost { background: #fff; border-color: var(--line); color: var(--ink); }
.btn--ghost.btn--press,
.btn--ghost-hover { background: #fafbfc; border-color: #d4d8e1; }
.btn--inline { display: inline-flex; }
.btn--sm { height: 34px; padding: 0 12px; font-size: 12.5px; border-radius: 8px; }
.btn--block { width: 100%; }
.btn[disabled], .btn.is-disabled {
  background: var(--line-soft);
  border-color: var(--line);
  color: var(--faint);
}
.btn--ghost[disabled], .btn--ghost.is-disabled {
  background: #fff;
  border-color: var(--line-soft);
  color: var(--faint);
}
.btn-row { display: flex; gap: 10px; margin-top: 14px; }
.btn-row .btn { flex: 1; }

/* —— 表单：细线 + 9px 圆角，聚焦时 3px 蓝环 —— */
.field { display: flex; flex-direction: column; gap: 6px; margin-bottom: 14px; }
.field__label { font-size: 12.5px; font-weight: 600; color: var(--ink2); }
.field__hint { font-size: 11.5px; color: var(--faint); }
.input {
  display: flex;
  align-items: center;
  width: 100%;
  min-height: 44px;
  padding: 0 12px;
  border: 1px solid var(--line);
  border-radius: var(--radius-sm);
  background: #fff;
  font-size: 14px;
  color: var(--ink);
  transition: border-color 160ms var(--ease), box-shadow 160ms var(--ease);
}
.input__control {
  flex: 1;
  min-width: 0;
  height: 42px;
  font-size: 14px;
  color: var(--ink);
  background: transparent;
}
.input--focus { border-color: #c3cdf5; box-shadow: 0 0 0 3px rgba(22, 119, 255, 0.1); }
.input--picker { justify-content: space-between; }
.input__value { flex: 1; min-width: 0; font-size: 14px; color: var(--ink); }
.ph { color: var(--faint); font-size: 14px; }
.caret {
  flex: none;
  width: 7px;
  height: 7px;
  margin: -3px 4px 0 10px;
  border-right: 1.5px solid var(--faint);
  border-bottom: 1.5px solid var(--faint);
  transform: rotate(45deg);
}
.textarea {
  width: 100%;
  min-height: 110px;
  padding: 10px 12px;
  border: 1px solid var(--line);
  border-radius: var(--radius-sm);
  background: #fff;
  font-size: 14px;
  line-height: 1.68;
  color: var(--ink);
}
.textarea--focus { border-color: #c3cdf5; box-shadow: 0 0 0 3px rgba(22, 119, 255, 0.1); }

/* —— 标签：mono 小字，5px 圆角 —— */
.tag {
  display: inline-flex;
  align-items: center;
  gap: 4px;
  height: 20px;
  padding: 0 7px;
  border: 1px solid var(--line);
  border-radius: 5px;
  background: #fcfcfe;
  font-family: var(--font-mono);
  font-size: 10.5px;
  line-height: 1;
  color: var(--ink2);
  white-space: nowrap;
}
.tag--blue { border-color: #dde6fb; background: #f4f7ff; color: var(--brand-ink); }
.tag--ink { border-color: var(--ink); background: var(--ink); color: #fff; }
.tag--plain { border: 0; background: transparent; padding: 0; color: var(--muted); }

/* —— 状态提示：细线 + 浅底 + 左色条，与 Web .notice 同语汇 —— */
.notice {
  padding: 12px 14px;
  border: 1px solid var(--line);
  border-left: 2px solid var(--faint);
  border-radius: 0 10px 10px 0;
  background: #fff;
  font-size: 13px;
  line-height: 1.7;
  color: var(--ink2);
}
.notice + .notice { margin-top: 8px; }
.notice--err { border-left-color: #e0857c; background: #fef7f6; }
.notice--warn { border-left-color: #e0b25c; background: #fdf9f0; }
.notice--info { border-left-color: #9fb2e0; background: #f8faff; }
.notice__row {
  display: flex;
  align-items: center;
  gap: 10px;
  flex-wrap: wrap;
  margin-top: 10px;
}

/* —— KPI 数据条：沿用 Web .kpis 的分隔线语言 —— */
.kpis {
  display: flex;
  border-top: 1px solid var(--line);
  border-bottom: 1px solid var(--line);
}
.kpi { flex: 1; position: relative; padding: 14px 0 14px 16px; min-width: 0; }
.kpi:first-child { padding-left: 0; }
.kpi + .kpi::before {
  content: "";
  position: absolute;
  left: 0;
  top: 16px;
  bottom: 16px;
  width: 1px;
  background: var(--line);
}
.kpi__num {
  display: block;
  font-family: var(--font-mono);
  font-size: 22px;
  font-weight: 700;
  letter-spacing: -0.6px;
  line-height: 1.25;
  color: var(--ink);
}
.kpi__label { font-size: 12px; color: var(--muted); }

/* —— 列表行：检索 / 流水 / 导航条目共用 —— */
.rows { display: flex; flex-direction: column; gap: 8px; }
.row {
  display: flex;
  align-items: center;
  gap: 12px;
  padding: 14px;
  border: 1px solid var(--line);
  border-radius: var(--radius-sm);
  background: #fff;
  font-size: 13.5px;
  color: var(--ink2);
}
.row--press { border-color: #d8dce6; background: #fcfcfe; }
.row__main { flex: 1; min-width: 0; }
.row__title { font-size: 14px; font-weight: 600; color: var(--ink); }
.row__meta { margin-top: 3px; font-size: 12.5px; color: var(--muted); }
.row__num {
  margin-left: auto;
  font-family: var(--font-mono);
  font-size: 13px;
  color: var(--ink);
  font-variant-numeric: tabular-nums;
}
.chev {
  flex: none;
  width: 8px;
  height: 8px;
  border-right: 1.5px solid var(--faint);
  border-bottom: 1.5px solid var(--faint);
  transform: rotate(-45deg);
}

.empty {
  padding: 16px 0;
  font-size: 13px;
  color: var(--muted);
  text-align: center;
}
.divider { height: 1px; background: var(--line-soft); margin: 14px 0; }
</style>
