# 生产向组件开关

开发默认（`scripts/dev-api.ps1`）使用 H2 + 内存判题队列 + `judge.executor=auto`（无 Docker 镜像则 mock）+ 搜索 LIKE + AI 模板降级。下列组件代码已接入，按需打开。

## 判题沙箱（Docker）

```powershell
.\scripts\build-sandbox.ps1
.\scripts\verify-sandbox.ps1            # 检查镜像是否存在
.\scripts\verify-sandbox.ps1 -Smoke     # 可选：镜像内最小 Python 冒烟
$env:CODEPATH_JUDGE_EXECUTOR = 'docker' # 或保持 auto（有镜像则自动走 docker）
.\scripts\dev-api.ps1
```

一键 MySQL + RocketMQ + 沙箱：`.\scripts\dev-api-sandbox.ps1`（需先起 MySQL / RocketMQ）。

开发机无 Docker：镜像未构建时 `executor=auto` 会降级 **mock**，判题结果可用但不等于生产隔离。改 Dockerfile / `run.sh` 后必须重建镜像。

语言：`java` / `cpp` / `python` / `javascript` / `go` / `rust` / `csharp`（Mono）/ `kotlin`。白名单见 `JudgeLanguages`。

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

## LiveKit（面试 SFU）

默认关闭。启用后，AI 面试「实时语音」优先走 LiveKit 房间（麦克风上行 + 面试官 TTS Data/音轨）；未启用时回退本机 WebRTC 信令 + `/voice` 存证 + 浏览器/云端 TTS。

```powershell
.\scripts\dev-livekit.ps1
$env:CODEPATH_LIVEKIT_ENABLED = 'true'
$env:CODEPATH_LIVEKIT_URL = 'ws://127.0.0.1:7880'
$env:CODEPATH_LIVEKIT_API_KEY = 'devkey'
$env:CODEPATH_LIVEKIT_API_SECRET = 'codepath_livekit_dev_secret_32b!!'  # ≥32 字节；勿用 livekit --dev 短 secret
.\scripts\dev-api.ps1
```

等价：`deploy/docker` 下 `docker compose --profile livekit up -d`（`--keys` 与上表一致）。运营后台「系统状态」可查看是否已配置；面试页会提示当前 RTC 通道；连上后 hint 显示「LiveKit SFU 已入房」。

## 真实模型 Provider

配置 OpenAI 兼容接口（亦可用 DeepSeek 映射）：

- `CODEPATH_OPENAI_API_KEY`
- `CODEPATH_OPENAI_BASE_URL`（可选）
- `CODEPATH_OPENAI_MODEL`（可选）

未配置密钥时 `LlmProviderRouter` 降级模板结果，前端会标注「模板降级」。

## 对象存储

默认本地目录；MinIO：`.\scripts\dev-minio.ps1` 后设 `CODEPATH_STORAGE_ENABLED=true`、`CODEPATH_STORAGE_TYPE=minio`。
