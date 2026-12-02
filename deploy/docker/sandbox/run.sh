#!/usr/bin/env bash
# 用法: run.sh <compile|run> <language> <timeLimitMs>
# compile: 在 /workspace 编译；成功 exit 0，失败 exit 2 且 compile.err 有内容
# run: 读取 /workspace/input.txt，写出 stdout.txt / stderr.txt / meta.env
# 若存在 nsjail 且 CODEPATH_USE_NSJAIL=1，则用 nsjail 包裹用户程序
set -u
MODE="${1:-}"
LANG="${2:-}"
TL_MS="${3:-2000}"

cd /workspace || exit 99

tl_sec() {
  awk -v ms="$TL_MS" 'BEGIN { s=ms/1000; if (s < 0.1) s=0.1; printf "%.3f", s }'
}

if [[ "$MODE" == "compile" ]]; then
  case "$LANG" in
    java)
      javac Main.java 2>compile.err
      ec=$?
      ;;
    cpp)
      g++ -O2 -std=c++17 Main.cpp -o Main 2>compile.err
      ec=$?
      ;;
    python)
      python3 -m py_compile Main.py 2>compile.err
      ec=$?
      ;;
    javascript|js)
      # Node 语法检查；无独立编译产物
      node --check Main.js 2>compile.err
      ec=$?
      ;;
    go|golang)
      # 只读 rootfs：缓存落到 /tmp；单文件用 GOPATH 模式避免拉模块
      export GOCACHE=/tmp/gocache GOPATH=/tmp/gopath GO111MODULE=off
      mkdir -p "$GOCACHE" "$GOPATH"
      go build -o Main Main.go 2>compile.err
      ec=$?
      ;;
    rust)
      export CARGO_HOME=/tmp/cargo TMPDIR=/tmp
      mkdir -p "$CARGO_HOME"
      rustc -O Main.rs -o Main 2>compile.err
      ec=$?
      ;;
    csharp|cs)
      # Mono：单文件编译为 Main.exe（语言 id 统一 csharp）
      mcs -optimize+ -out:Main.exe Main.cs 2>compile.err
      ec=$?
      ;;
    kotlin|kt)
      # 打成带 runtime 的可执行 jar，运行只需 java
      export JAVA_HOME="${JAVA_HOME:-/usr/lib/jvm/java-17-openjdk-amd64}"
      kotlinc Main.kt -include-runtime -d Main.jar 2>compile.err
      ec=$?
      ;;
    *)
      echo "unsupported language" >compile.err
      exit 2
      ;;
  esac
  if [[ $ec -ne 0 ]]; then
    exit 2
  fi
  exit 0
fi

if [[ "$MODE" != "run" ]]; then
  echo "unknown mode" >&2
  exit 99
fi

TL="$(tl_sec)"
: > stdout.txt
: > stderr.txt
START_NS=$(date +%s%N)

use_nsjail=0
if [[ "${CODEPATH_USE_NSJAIL:-0}" == "1" ]] && command -v nsjail >/dev/null 2>&1; then
  use_nsjail=1
fi

run_with_timeout() {
  timeout --signal=KILL "${TL}s" "$@" < input.txt > stdout.txt 2>stderr.txt
}

run_with_nsjail() {
  # 无网络、限制时间与地址空间；工作目录 /workspace
  nsjail \
    -Mo \
    --quiet \
    --user 65534 \
    --group 65534 \
    --hostname jail \
    --time_limit "${TL}" \
    --rlimit_as 512 \
    --rlimit_cpu "${TL%.*}" \
    --rlimit_fsize 32 \
    --rlimit_nofile 64 \
    --disable_proc \
    --iface_no_lo \
    --cwd /workspace \
    --bindmount_ro /usr \
    --bindmount_ro /lib \
    --bindmount_ro /lib64 \
    --bindmount_ro /bin \
    --bindmount /workspace \
    -- /usr/bin/env "$@" < input.txt > stdout.txt 2>stderr.txt
}

run_cmd() {
  if [[ "$use_nsjail" == "1" ]]; then
    run_with_nsjail "$@"
  else
    run_with_timeout "$@"
  fi
}

case "$LANG" in
  java)
    run_cmd java -Xss8m -Xmx192m Main
    ec=$?
    ;;
  cpp)
    run_cmd ./Main
    ec=$?
    ;;
  python)
    run_cmd python3 Main.py
    ec=$?
    ;;
  javascript|js)
    run_cmd node Main.js
    ec=$?
    ;;
  go|golang)
    run_cmd ./Main
    ec=$?
    ;;
  rust)
    run_cmd ./Main
    ec=$?
    ;;
  csharp|cs)
    run_cmd mono Main.exe
    ec=$?
    ;;
  kotlin|kt)
    run_cmd java -jar Main.jar
    ec=$?
    ;;
  *)
    echo "unsupported" >stderr.txt
    ec=99
    ;;
esac

END_NS=$(date +%s%N)
ELAPSED_MS=$(( (END_NS - START_NS) / 1000000 ))
{
  echo "EXIT_CODE=$ec"
  echo "TIME_MS=$ELAPSED_MS"
  echo "NSJAIL=$use_nsjail"
} > meta.env

# 124 = timeout（timeout 命令）；nsjail 超时亦非 0
exit 0
