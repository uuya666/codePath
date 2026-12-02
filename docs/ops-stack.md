# 生产向组件开关

开发默认（`scripts/dev-api.ps1`）使用 H2 + 内存判题队列 + `judge.executor=auto`（无 Docker 镜像则 mock）+ 搜索 LIKE + AI 模板降级。下列组件代码已接入，按需打开。

## 判题沙箱（Docker）

```powershell
.\scripts\build-sandbox.ps1
$env:CODEPATH_JUDGE_EXECUTOR = 'docker'   # 或保持 auto
.\scripts\dev-api.ps1
```

一键 MySQL + RocketMQ + 沙箱：`.\scripts\dev-api-sandbox.ps1`（需先起 MySQL / RocketMQ）。

语言：`java` / `cpp` / `python` / `javascript` / `go` / `rust` / `csharp`（Mono）/ `kotlin`。改 Dockerfile 后必须重建镜像。白名单见 `JudgeLanguages`。

资源配额（环境变量，对应 `codepath.judge.sandbox.*`）：

| 变量 | 默认 | 含义 |
| --- | --- | --- |
| `CODEPATH_SANDBOX_CPUS` | `1` | 容器 CPU 上限 |
| `CODEPATH_SANDBOX_PIDS_LIMIT` | `64` | 进程数上限 |
| `CODEPATH_SANDBOX_TMPFS_MB` | `512` | `/tmp` 大小（Go/Rust 编译缓存） |
| `CODEPATH_SANDBOX_COMPILE_TIMEOUT_MS` | `90000` | 外层编译等待 |
| `CODEPATH_SANDBOX_RUN_TIMEOUT_BUFFER_MS` | `5000` | 运行外层超时 = 题面时限 + 缓冲 |
| 题面 `memoryLimitMb` | 题库字段 | 映射为 Docker `--memory` |

## RocketMQ + 独立 Worker

```powershell
.\scripts\dev-rocketmq.ps1
.\scripts\dev-redis.ps1          # Worker SSE 回传建议开
.\scripts\dev-api-rocketmq.ps1   # API：produce=true，可设 consume=false
.\scripts\dev-judge-worker.ps1   # Worker：消费 + docker 沙箱
```

一键准备依赖 + 打包提示：`.\scripts\dev-judge-stack.ps1`。可并行启动多个 Worker（同一 `GID_CODEPATH_JUDGE`）做水平扩展；槽位由 `CODEPATH_JUDGE_QUEUE_WORKERS`（进程内并发）与消费者实例数共同决定。

环境变量见 `application.yml`：`CODEPATH_JUDGE_QUEUE_MODE`、`CODEPATH_JUDGE_PRODUCE` / `CONSUME`、`CODEPATH_ROCKETMQ_NAME_SERVER`。

## Elasticsearch

```powershell
.\scripts\dev-elasticsearch.ps1
$env:CODEPATH_SEARCH_BACKEND = 'elasticsearch'  # 或 auto
```

运营后台「系统状态」可重建 ES / 向量索引并试搜。

## 真实模型 Provider

配置 OpenAI 兼容接口（亦可用 DeepSeek 映射）：

- `CODEPATH_OPENAI_API_KEY`
- `CODEPATH_OPENAI_BASE_URL`（可选）
- `CODEPATH_OPENAI_MODEL`（可选）

未配置密钥时 `LlmProviderRouter` 降级模板结果，前端会标注「模板降级」。

## 对象存储

默认本地目录；MinIO：`.\scripts\dev-minio.ps1` 后设 `CODEPATH_STORAGE_ENABLED=true`、`CODEPATH_STORAGE_TYPE=minio`。
