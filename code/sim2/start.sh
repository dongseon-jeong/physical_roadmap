#!/bin/bash
set -euo pipefail
echo "microduck_rl $(cat /opt/rl-version)"
case "${1:-}" in
  learn)
    shift
    exec train "$TASK" --env.scene.num-envs "$NUM_ENVS" \
      --agent.logger tensorboard --agent.max-iterations "$ITERATIONS" \
      --agent.save-interval "$SAVE_INTERVAL" --agent.run-name "$RUN_NAME" "$@"
    ;;
  view)
    shift
    args=(--viewer viser --num-envs 1)
    if [[ "$CHECKPOINT" == zero ]]; then
      args+=(--agent zero)
    else
      if [[ "$CHECKPOINT" == latest ]]; then
        find logs -name 'model_*.pt' -print -quit | grep -q . || {
          echo 'No checkpoint yet. Train first or set CHECKPOINT=zero.' >&2
          exit 2
        }
      elif [[ ! -s "$CHECKPOINT" ]]; then
        echo "Missing checkpoint: $CHECKPOINT" >&2
        exit 2
      fi
      args+=(--checkpoint-file "$CHECKPOINT")
    fi
    exec play "$TASK" "${args[@]}" "$@"
    ;;
  check)
    python - <<'PY'
import torch, mujoco, warp, viser, tensorboard, mjlab
assert torch.cuda.is_available(), "CUDA unavailable"
print(torch.cuda.get_device_name(), torch.__version__, mujoco.__version__)
print(torch.ones(8,device="cuda").sum().item())
warp.init()
PY
    for tool in train play; do
      help=$(COLUMNS=200 NO_COLOR=1 "$tool" "$TASK" --help)
      opts='--viewer --checkpoint-file --num-envs --agent'
      if [[ $tool == train ]]; then
        opts='--agent.logger tensorboard --agent.max-iterations --agent.save-interval --agent.run-name --env.scene.num-envs'
      fi
      for opt in $opts; do
        grep -Fq -- "$opt" <<< "$help" || { echo "Check $tool --help for $opt"; exit 1; }
      done
    done
    echo 'GPU and CLI check passed'
    ;;
  *) exec "$@" ;;
esac

