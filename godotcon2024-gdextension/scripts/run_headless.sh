#!/usr/bin/env bash
# Headless build/export/run helper for UHeM clusters.
# Drop this script into a scheduler job (sbatch/qsub) or invoke manually via ssh.

set -euo pipefail

###############################################################################
# Editable knobs (can also be overridden via environment variables)
###############################################################################
PROJECT_ROOT="${PROJECT_ROOT:-$(cd -- "$(dirname "$0")/.." && pwd)}"
BUILD_TARGET="${BUILD_TARGET:-template_debug}"   # template_debug | template_release
DEV_BUILD="${DEV_BUILD:-yes}"                     # yes | no
EXPORT_PRESET="${EXPORT_PRESET:-LinuxHeadless}"  # must exist in export_presets.cfg
RUN_SCENE="${RUN_SCENE:-res://drone.tscn}"        # Scene passed to --scene if desired
RUN_OUTPUT_ROOT="${RUN_OUTPUT_ROOT:-$PROJECT_ROOT/runs}"  # Where artifacts land
GODOT_BIN="${GODOT_BIN:-$PROJECT_ROOT/bin/linux/godot.linuxbsd.opt.tools.x86_64}"
GODOT_PCK="${GODOT_PCK:-$PROJECT_ROOT/project/bin/linux/project.pck}"
SIM_ARGS=${SIM_ARGS:-""}                           # Extra args consumed by your scene/script
###############################################################################

# Example module setup (uncomment/adjust per UHeM wiki guidance)
# module purge
# module load git
# module load gcc/13.2.0
# module load cmake/3.27.6
# module load scons/4.7.0
# module load godot/4.2.0

cd "$PROJECT_ROOT"
mkdir -p "$RUN_OUTPUT_ROOT" "project/bin/linux"

RUN_ID=$(date -u +"%Y%m%d_%H%M%S")
RUN_OUTPUT_DIR="$RUN_OUTPUT_ROOT/$RUN_ID"
mkdir -p "$RUN_OUTPUT_DIR"
export RUN_OUTPUT_DIR

echo "[run_headless] Building GDExtension ($BUILD_TARGET, dev_build=$DEV_BUILD)"
scons platform=linux target="$BUILD_TARGET" dev_build="$DEV_BUILD"

echo "[run_headless] Exporting Godot pack via preset '$EXPORT_PRESET'"
"$GODOT_BIN" --headless \
  --path project \
  --export-pack "$EXPORT_PRESET" "$GODOT_PCK"

echo "[run_headless] Launching simulation"
"$GODOT_BIN" --headless \
  --path project \
  --main-pack "$GODOT_PCK" \
  --scene "$RUN_SCENE" \
  --write-log \
  --quit \
  -- "$SIM_ARGS" \
  >"$RUN_OUTPUT_DIR/stdout.log" \
  2>"$RUN_OUTPUT_DIR/stderr.log"

echo "[run_headless] Run folder: $RUN_OUTPUT_DIR"
echo "[run_headless] Done"
