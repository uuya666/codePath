#!/usr/bin/env python3
"""从运行中的 springdoc spec 生成 Markdown 接口文档。

用法：
    python scripts/gen_api_doc.py
    python scripts/gen_api_doc.py --spec openapi/openapi.generated.json --out docs/API.md

事实来源：spec（路径/参数/请求体/响应结构/约束）。
文案来源：scripts/api-doc-desc.json（模块简介、接口说明、字段说明）。
两者的分工是刻意的：结构不允许手写，文案不允许编造。
"""
from __future__ import annotations

import argparse
import json
import re
import sys
from collections import OrderedDict
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
CTRL_GLOB = "codepath-api/src/main/java/com/codepath/api/controller/*.java"
VERBS = ("get", "post", "put", "delete", "patch")

# ---- SecurityConfig.java 中的放行规则（保持与源码一致）----
ANON_EXACT = [
    ("*", "/"),
    ("*", "/actuator/health"),
    ("*", "/v3/api-docs/**"),
    ("*", "/swagger-ui/**"),
    ("*", "/swagger-ui.html"),
    ("*", "/api/v1/auth/register"),
    ("*", "/api/v1/auth/login"),
]
ANON_METHOD = [
    ("GET", "/api/v1/categories/**"),
    ("GET", "/api/v1/courses/**"),
    ("GET", "/api/v1/problems/**"),
    ("GET", "/api/v1/camps"),
    ("GET", "/api/v1/camps/*"),
    ("GET", "/api/v1/camps/*/assets"),
    ("GET", "/api/v1/camps/*/assets/*/content"),
    ("GET", "/api/v1/learning-paths/**"),
    ("GET", "/api/v1/knowledge-points/**"),
    ("GET", "/api/v1/search/**"),
    ("GET", "/api/v1/meta/**"),
    ("GET", "/api/v1/community/posts"),
    ("GET", "/api/v1/community/posts/*"),
    ("GET", "/api/v1/growth/leaderboard"),
    ("POST", "/api/v1/practice/run"),
]
ADMIN_PREFIX = "/api/v1/admin/"


def glob_match(pattern: str, path: str) -> bool:
    """AntPathMatcher 的简化实现：* 单段，** 多段且可匹配零段。"""
    if pattern == path:
        return True
    rx = re.escape(pattern)
    rx = rx.replace(r"/\*\*", "(?:/.*)?")
    rx = rx.replace(r"\*\*/", "(?:.*/)?")
    rx = rx.replace(r"\*\*", ".*").replace(r"\*", "[^/]*")
    return re.fullmatch(rx, path) is not None


def auth_of(method: str, path: str) -> str:
    for m, p in ANON_METHOD:
        if m == method and glob_match(p, path):
            return "匿名可访问"
    for m, p in ANON_EXACT:
        if (m == "*" or m == method) and glob_match(p, path):
            return "匿名可访问"
    if path.startswith(ADMIN_PREFIX):
        return "需登录（ADMIN / CONTENT_OPS）"
    return "需登录（Bearer Token）"


# ---------------- 源码 JavaDoc 兜底 ----------------
def controller_docs() -> dict[tuple[str, str], dict]:
    """扫描 controller，取方法 JavaDoc 与类 JavaDoc；仅作兜底，不覆盖人工文案。"""
    out: dict[tuple[str, str], dict] = {}
    for f in sorted(ROOT.glob(CTRL_GLOB)):
        text = f.read_text(encoding="utf-8", errors="ignore")
        cm = re.search(r"@RequestMapping\(\s*(?:path\s*=\s*)?\"([^\"]*)\"", text)
        base = cm.group(1) if cm else ""
        for m in re.finditer(r"@(Get|Post|Put|Delete|Patch)Mapping\s*\(([^)]*)\)", text):
            verb = m.group(1).upper()
            arg = m.group(2)
            pm = re.search(r"(?:path|value)\s*=\s*\"([^\"]*)\"", arg) or re.search(r"\"([^\"]*)\"", arg)
            sub = pm.group(1) if pm else ""
            tail = text[m.end():m.end() + 1200]
            nm = re.search(r"\bpublic\s+[\w<>\[\],\s?.]+?\s+(\w+)\s*\(", tail)
            if not nm:
                continue
            jd = re.search(r"/\*\*(.*?)\*/\s*(?:@\w+(?:\([^)]*\))?\s*)*$",
                           text[:m.start()], re.S)
            doc = ""
            if jd:
                doc = " ".join(x.strip(" *") for x in jd.group(1).strip().splitlines())
                doc = re.sub(r"\s+", " ", doc).strip()
                # 类级 JavaDoc 被误捕获时丢弃（不含换行且以类声明结尾的情况）
                if doc.endswith("{") or len(doc) > 120:
                    doc = ""
            out[(verb, (base + sub) or "/")] = {"method": nm.group(1), "doc": doc}
    return out


# ---------------- 渲染工具 ----------------
def ref_name(schema: dict) -> str | None:
    r = schema.get("$ref")
    return r.rsplit("/", 1)[-1] if r else None


def type_str(schema: dict, spec: dict | None = None) -> str:
    if not isinstance(schema, dict):
        return "object"
    r = ref_name(schema)
    if r:
        if r.startswith("ApiResponse") and spec:
            return envelope_str(r, spec)
        return f"`{pretty_generic(r)}`"
    t = schema.get("type", "object")
    if t == "array":
        return f"array<{type_str(schema.get('items', {}), spec)}>"
    fmt = schema.get("format")
    if t in ("integer", "number") and fmt:
        return f"{t}({fmt})"
    if t == "string" and fmt:
        return f"string({fmt})"
    return t


def pretty_generic(name: str) -> str:
    """PageResultCourseCard / ApiResponseListXxx 这类被 Spring 摊平的泛型名，还原成可读形式。"""
    for prefix, wrap in (("PageResult", "PageResult<{}>"), ("ApiResponseList", "List<{}>")):
        if name.startswith(prefix) and len(name) > len(prefix):
            return wrap.format(name[len(prefix):])
    return name


def envelope_str(name: str, spec: dict) -> str:
    """把 ApiResponseXxx 这类包装模型表述成 ApiResponse<Xxx>，比裸类名可读。"""
    sch = spec.get("components", {}).get("schemas", {}).get(name, {})
    data = (sch.get("properties") or {}).get("data")
    if data is None:
        inner = "void"
    else:
        r = ref_name(data)
        if r:
            inner = pretty_generic(r)
        elif data.get("type") == "array":
            it = data.get("items", {})
            ir = ref_name(it)
            inner = f"array<{pretty_generic(ir)}>" if ir else f"array<{it.get('type', 'object')}>"
        elif data.get("type") == "object":
            inner = "object"
        else:
            inner = data.get("type", "unknown")
    return f"`ApiResponse<{inner}>`"


def constraints(schema: dict) -> str:
    bits = []
    if "minLength" in schema or "maxLength" in schema:
        bits.append(f"长度 {schema.get('minLength', 0)}–{schema.get('maxLength', '∞')}")
    if "minimum" in schema or "maximum" in schema:
        bits.append(f"范围 {schema.get('minimum', '-∞')}–{schema.get('maximum', '∞')}")
    if "pattern" in schema:
        bits.append(f"`{schema['pattern']}`")
    if "enum" in schema:
        bits.append("枚举 " + " / ".join(f"`{v}`" for v in schema["enum"]))
    if "default" in schema:
        bits.append(f"默认 `{schema['default']}`")
    return "；".join(bits) if bits else "—"


def example_for(schema: dict, spec: dict, depth: int = 0) -> object:
    if depth > 3:
        return {}
    r = ref_name(schema)
    if r:
        return example_for(spec["components"]["schemas"].get(r, {}), spec, depth + 1)
    t = schema.get("type")
    if t == "array":
        return [example_for(schema.get("items", {}), spec, depth + 1)]
    if t == "object" or "properties" in schema:
        return {k: example_for(v, spec, depth + 1) for k, v in (schema.get("properties") or {}).items()}
    if t == "integer":
        return 0
    if t == "number":
        return 0.0
    if t == "boolean":
        return True
    if schema.get("enum"):
        return schema["enum"][0]
    return "string"


def field_table(schema: dict, spec: dict, notes: dict, indent: str = "") -> list[str]:
    r = ref_name(schema)
    if r:
        schema = spec["components"]["schemas"].get(r, {})
    props = schema.get("properties")
    if not props:
        return [f"{indent}（无结构化字段，类型：{type_str(schema, spec)}）"]
    required = set(schema.get("required") or [])
    lines = [f"{indent}| 字段 | 类型 | 必填 | 约束 | 说明 |",
             f"{indent}| --- | --- | --- | --- | --- |"]
    for name, ps in props.items():
        if isinstance(ps, dict) and "$ref" in ps:
            ps_disp = ps
        else:
            ps_disp = ps if isinstance(ps, dict) else {}
        note = notes.get(name, "—")
        lines.append(
            f"{indent}| `{name}` | {type_str(ps_disp, spec)} | {'是' if name in required else '否'} "
            f"| {constraints(ps_disp)} | {note} |")
    return lines


def json_block(obj: object) -> list[str]:
    return ["```json", json.dumps(obj, ensure_ascii=False, indent=2), "```"]


def main() -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument("--spec", default=str(ROOT / "openapi/openapi.generated.json"))
    ap.add_argument("--out", default=str(ROOT / "docs/API.md"))
    ap.add_argument("--desc", default=str(ROOT / "scripts/api-doc-desc.json"))
    args = ap.parse_args()

    spec = json.loads(Path(args.spec).read_text(encoding="utf-8"))
    meta = json.loads(Path(args.desc).read_text(encoding="utf-8"))
    notes = meta.get("fieldNotes", {})
    descs = meta.get("endpoints", {})
    modules = meta.get("modules", {})
    docs = controller_docs()

    # 归组
    groups: "OrderedDict[str, list]" = OrderedDict()
    for path, item in spec["paths"].items():
        for verb, op in item.items():
            if verb not in VERBS:
                continue
            tag = (op.get("tags") or ["untagged"])[0]
            groups.setdefault(tag, []).append((verb.upper(), path, op))

    order = [t for t in meta.get("moduleOrder", []) if t in groups]
    order += [t for t in groups if t not in order]
    for tag in groups:  # 模块内按路径排序，便于查阅
        groups[tag].sort(key=lambda x: (x[1], x[0]))
    total_ops = sum(len(v) for v in groups.values())

    out: list[str] = []
    w = out.append
    w("# CodePath 接口文档")
    w("")
    w("> 由 `scripts/gen_api_doc.py` 从运行中的 `springdoc` 规范生成：路径、参数、请求体、"
      "响应结构与约束均来自代码反射结果；文字说明来自 `scripts/api-doc-desc.json`。")
    w("")
    w(f"- **接口总数**：{total_ops} 个操作（{len(spec['paths'])} 条路径，"
      f"{len(spec.get('components', {}).get('schemas', {}))} 个数据模型）")
    w(f"- **模块数**：{len(groups)}")
    w("- **生成命令**：`python scripts/gen_api_doc.py`（需先启动 api 服务）")
    w("")

    # 目录
    w("## 目录")
    for i, tag in enumerate(order, 1):
        m = modules.get(tag, {})
        w(f"{i}. [{m.get('title', tag)}](#mod-{i})")
    w(f"{len(order) + 1}. [通用约定](#mod-{len(order) + 1})")
    w(f"{len(order) + 2}. [附录 A：数据模型](#mod-{len(order) + 2})")
    w(f"{len(order) + 3}. [附录 B：如何更新本文档](#mod-{len(order) + 3})")
    w("")

    # 各模块
    for i, tag in enumerate(order, 1):
        m = modules.get(tag, {})
        ops = groups[tag]
        w(f'<a id="mod-{i}"></a>')
        w("")
        w(f"## {i}. {m.get('title', tag)}")
        w("")
        if m.get("desc"):
            w(f"> {m['desc']}")
            w("")
        w(f"`{tag}` · 共 {len(ops)} 个接口")
        w("")
        w("| 方法 | 路径 | 说明 | 鉴权 |")
        w("| --- | --- | --- | --- |")
        for verb, path, _ in ops:
            d = descs.get(f"{verb} {path}", {})
            w(f"| {verb} | `{path}` | {d.get('summary', '—')} | {auth_of(verb, path)} |")
        w("")
        for verb, path, op in ops:
            key = f"{verb} {path}"
            d = descs.get(key, {})
            fallback = docs.get((verb, path), {})
            summary = d.get("summary") or fallback.get("doc") or op.get("summary") or "—"
            w(f"### `{verb} {path}`")
            w("")
            w(f"**{summary}**")
            w("")
            extra = d.get("note")
            if extra:
                w(extra)
                w("")
            w(f"- 鉴权：{auth_of(verb, path)}")
            if d.get("scope"):
                w(f"- 归属：{d['scope']}")
            # 参数
            params = op.get("parameters") or []
            pp = [p for p in params if p.get("in") == "path"]
            qp = [p for p in params if p.get("in") == "query"]
            if pp:
                w("")
                w("**路径参数**")
                w("")
                w("| 参数 | 类型 | 必填 | 说明 |")
                w("| --- | --- | --- | --- |")
                for p in pp:
                    w(f"| `{p['name']}` | {type_str(p.get('schema', {}), spec)} | 是 "
                      f"| {notes.get(p['name'], '—')} |")
            if qp:
                w("")
                w("**查询参数**")
                w("")
                w("| 参数 | 类型 | 必填 | 约束 | 说明 |")
                w("| --- | --- | --- | --- | --- |")
                for p in qp:
                    w(f"| `{p['name']}` | {type_str(p.get('schema', {}), spec)} "
                      f"| {'是' if p.get('required') else '否'} "
                      f"| {constraints(p.get('schema', {}))} | {notes.get(p['name'], '—')} |")
            # 请求体
            rb = op.get("requestBody")
            if rb:
                content = rb.get("content", {})
                mime = next(iter(content), "application/json")
                sch = content[mime].get("schema", {})
                w("")
                w(f"**请求体**（`{mime}`，{'必填' if rb.get('required') else '可选'}）")
                w("")
                out.extend(field_table(sch, spec, notes))
                if mime == "application/json":
                    w("")
                    w("<details><summary>请求示例（按 schema 生成，值需替换）</summary>")
                    w("")
                    out.extend(json_block(example_for(sch, spec)))
                    w("")
                    w("</details>")
            # 响应
            w("")
            w("**响应**")
            w("")
            w("| 状态码 | 数据结构 |")
            w("| --- | --- |")
            for code in sorted(op.get("responses", {})):
                r = op["responses"][code]
                sch = next(iter(r.get("content", {}).values()), {}).get("schema", {})
                w(f"| {code} | {type_str(sch, spec) if sch else r.get('description', '—')} |")
            w("")

    # 通用约定
    n = len(order) + 1
    w(f'<a id="mod-{n}"></a>')
    w("")
    w(f"## {n}. 通用约定")
    w("")
    w("### 基础信息")
    w("")
    for s in spec.get("servers", []):
        w(f"- 服务地址：`{s['url']}`")
    w("- 数据格式：`application/json`（文件下载/上传接口单独标注）")
    w("- 字符编码：UTF-8")
    w("- CORS：允许任意 Origin、方法 `GET/POST/PUT/PATCH/DELETE/OPTIONS`、任意 Header，"
      "`allowCredentials=true`")
    w("")
    w("### 统一响应")
    w("")
    w("所有 JSON 接口统一返回以下信封，`data` 为各接口的具体载荷：")
    w("")
    w("| 字段 | 类型 | 说明 |")
    w("| --- | --- | --- |")
    w("| `code` | integer | `0` 表示成功，非 0 为业务错误码，取值见下方错误码表 |")
    w("| `message` | string | 成功时为 `ok`，失败时为可直接展示的中文提示 |")
    w("| `data` | any | 业务数据；无返回值的接口为 `null` |")
    w("| `traceId` | string | 链路追踪标识，排查线上问题时可提供给后端 |")
    w("")
    w("```json")
    w('{ "code": 0, "message": "ok", "data": { }, "traceId": null }')
    w("```")
    w("")
    w("### 鉴权")
    w("")
    w("- 采用 JWT 无状态认证：请求头 `Authorization: Bearer <token>`。")
    w("- SSE 接口（`text/event-stream`）无法自定义请求头，可用查询参数 `?access_token=<token>` 传递。")
    w("- 角色：`ADMIN`、`CONTENT_OPS` 可访问 `/api/v1/admin/**`；其余接口只需登录。")
    w("- 未登录/令牌失效返回 `40100`，权限不足返回 `40300`。")
    w("")
    w("### 分页")
    w("")
    w("列表类接口统一使用 `page`（从 1 开始）与 `size` 作为查询参数，返回 "
      "`PageResult`：`{ items, total, page, size }`。")
    w("")
    w("### 错误码")
    w("")
    err = parse_error_codes()
    if err:
        w("| 错误码 | 含义 | 枚举名 |")
        w("| --- | --- | --- |")
        for name, code, msg in err:
            w(f"| `{code}` | {msg} | `{name}` |")
        w("")
        w("> 表结构取自 `codepath-common` 的 `ErrorCode` 枚举，`code` 直接透传在响应的 `code` 字段。")
    else:
        w("（未能解析 ErrorCode 枚举，请手工补充）")
    w("")

    # 附录 A
    n += 1
    w(f'<a id="mod-{n}"></a>')
    w("")
    w(f"## {n}. 附录 A：数据模型")
    w("")
    w("以下为 spec 中出现的全部请求/响应模型。`ApiResponse*` 系列是统一信封的包装，"
      "字段含义见「通用约定 › 统一响应」。")
    w("")
    for name, sch in sorted(spec.get("components", {}).get("schemas", {}).items()):
        w(f"### `{name}`")
        w("")
        if sch.get("description"):
            w(sch["description"])
            w("")
        if sch.get("type") == "array":
            w(f"- 类型：{type_str(sch, spec)}")
            w("")
            continue
        if not sch.get("properties"):
            w(f"- 类型：{type_str(sch, spec)}")
            w("")
            continue
        out.extend(field_table(sch, spec, notes))
        w("")

    # 附录 B
    n += 1
    w(f'<a id="mod-{n}"></a>')
    w("")
    w(f"## {n}. 附录 B：如何更新本文档")
    w("")
    w("```bash")
    w("# 1. 启动 api 服务（或确认已在 8080 运行）")
    w("# 2. 拉取最新规范并重新生成")
    w("curl -sS http://localhost:8080/v3/api-docs -o openapi/openapi.generated.json")
    w("python scripts/gen_api_doc.py")
    w("```")
    w("")
    w("接口有增删改时，重跑上述两条命令即可；若新增了模块或接口说明，"
      "在 `scripts/api-doc-desc.json` 里补 `modules` / `endpoints` 条目。")
    w("")

    Path(args.out).parent.mkdir(parents=True, exist_ok=True)
    Path(args.out).write_text("\n".join(out) + "\n", encoding="utf-8")

    # 自检
    missing = [f"{v} {p}" for t in groups for v, p, _ in groups[t] if f"{v} {p}" not in descs]
    print(f"写入 {args.out}")
    print(f"接口 {total_ops} 个，模块 {len(groups)} 个，数据模型 "
          f"{len(spec.get('components', {}).get('schemas', {}))} 个")
    print(f"缺少人工说明的接口：{len(missing)}")
    for x in missing[:20]:
        print("  -", x)
    stray = [k for k in descs if k not in {f"{v} {p}" for t in groups for v, p, _ in groups[t]}]
    if stray:
        print(f"文案中存在但 spec 里已不存在的接口：{len(stray)}")
        for x in stray[:10]:
            print("  -", x)
    return 0


def slug(text: str) -> str:
    return re.sub(r"[^\w\u4e00-\u9fa5]+", "", text).lower()


def parse_error_codes() -> list[tuple[str, str, str]]:
    f = ROOT / "codepath-common/src/main/java/com/codepath/common/error/ErrorCode.java"
    if not f.exists():
        return []
    text = f.read_text(encoding="utf-8", errors="ignore")
    return re.findall(r"(\w+)\((\d+),\s*\"([^\"]+)\"\)", text)


if __name__ == "__main__":
    sys.exit(main())
