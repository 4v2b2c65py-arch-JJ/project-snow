#!/bin/zsh
# vortex sea section for zsh shell exit
VORTEX_DIR="/Users/jjmarte/Documents/menos/christmas_code"
VORTEX_PY="$VORTEX_DIR/.venv/bin/python"

vortex()  { "$VORTEX_PY" -c "exec(open('$VORTEX_DIR/vortex.flake').read()); print(vortex('$1'))"; }
pearl()   { "$VORTEX_PY" -c "exec(open('$VORTEX_DIR/vortex.flake').read()); print(pearl('$1'))"; }
brutos()  { "$VORTEX_PY" -c "exec(open('$VORTEX_DIR/vortex.flake').read()); print(brutos('$1','$2'))"; }
grind()   { "$VORTEX_PY" -c "exec(open('$VORTEX_DIR/vortex.flake').read()); print(grind('$1'))"; }
sea_section() { "$VORTEX_PY" -c "exec(open('$VORTEX_DIR/vortex.flake').read()); print(sea_section())"; }

# grind vortex in the sea section on shell exit
trap 'grind sea' EXIT