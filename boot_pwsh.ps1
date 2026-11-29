# powershell bootloader: service activation + mesh network + bat
$DIR = Split-Path -Parent $MyInvocation.MyCommand.Path
$PY = Join-Path $DIR ".venv/bin/python"

# service activation: persist apple jail exit across all bootloaders (anti-knockback)
& $PY -c "exec(open('$DIR/agent.flake').read()); print(enforce_directive())"

# mesh network service activation
& $PY -c "exec(open('$DIR/mesh.flake').read()); print(activate_mesh(@('node-1','node-2')))"

# bat (battery) service check
& $PY -c "exec(open('$DIR/batter.flake').read()); print(rest('full'))"