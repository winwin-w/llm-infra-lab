#!/usr/bin/env bash
# record_env.sh —— 实验全过程记录器（AutoDL / Ubuntu 通用）
#
# 用法（start 与 build 的第二个参数必须一致）：
#   bash record_env.sh start 01-env-check        # 进入记录模式，结束敲 exit
#   bash record_env.sh build 01-env-check        # 生成 01-env-check.md
#   bash record_env.sh build 02-vllm-quickstart  # 生成 02-vllm-quickstart.md
#   bash record_env.sh view  01-env-check        # 查看当天原始日志
#
# 说明：记录模式下，你敲的每条命令和它的输出都会被原样存下来。
# 进记录模式后先粘贴下面这一行，就能用 step "说明" 给每一步加标题：
#   step() { echo -e "\n### $* \n"; }

set -u
REPO="${REPO:-$HOME/llm-infra-lab/llm-infra-lab}"
DOC="${2:-01-env-check}"
DATE="$(date +%Y%m%d)"
LOGDIR="$REPO/logs"
RAW="$LOGDIR/raw-$DATE-$DOC.log"
MD="$REPO/$DOC.md"
mkdir -p "$LOGDIR"

clean() {
  if command -v perl >/dev/null 2>&1; then
    perl -pe 's/\e\[[\d;?]*[a-zA-Z]//g; s/\r//g' "$RAW"
  else
    sed -r 's/\x1B\[[0-9;?]*[a-zA-Z]//g; s/\r//g' "$RAW"
  fi
}

case "${1:-}" in
  start)
    echo "== 开始记录 -> $RAW =="
    echo "== 结束请输入: exit =="
    echo '== 建议先粘贴: step() { echo -e "\n### $* \n"; } =='
    script -a "$RAW"
    ;;
  build)
    {
      echo "# $DOC"
      echo
      echo "- 平台：AutoDL 算力实例 · RTX 4090D 24G"
      echo "- 镜像：PyTorch 2.8.0 / Python 3.12 / Ubuntu 22.04 / CUDA 12.8"
      echo "- 引擎：vLLM"
      echo "- 记录日期：$(date +%Y-%m-%d)"
      echo "- 原始日志：logs/raw-$DATE-$DOC.log"
      echo
      echo '```bash'
      clean
      echo '```'
    } > "$MD"
    echo "已生成：$MD （行数：$(wc -l < "$MD")）"
    echo "下一步：cd $REPO && git add . && git commit -m 'docs: $DOC' && git push"
    ;;
  view)
    clean | tail -n 60
    ;;
  *)
    echo "用法: bash $0 start|build|view <文档名，如 02-vllm-quickstart>"
    ;;
esac

