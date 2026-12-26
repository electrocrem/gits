#!/usr/bin/env bash
# NVIDIA suspend: run with `sudo ./nvidia-sleep.sh`. Recent drivers (nvidia-open 555+) keep VRAM across sleep
# (NVreg_PreserveVideoMemoryAllocations=1 by default), and that only works when nvidia-suspend/resume/hibernate.service
# save it to NVreg_TemporaryFilePath and load it back. nvidia-utils ships them disabled; without them the machine enters
# S3 and never comes back: the power button then cold-boots it, so "sleep" looks like a shutdown (Dec 2026, RTX 5070:
# 13 suspends, 0 resumes). No NVIDIA card or driver: nothing to do.
#   ./nvidia-sleep.sh --revert   disables the three units again
set -euo pipefail
[[ $EUID -eq 0 ]] || { echo "run with sudo" >&2; exit 1; }
units=(nvidia-suspend.service nvidia-resume.service nvidia-hibernate.service)
[[ -e /usr/lib/systemd/system/nvidia-suspend.service ]] || { echo "no NVIDIA sleep units (nvidia-utils not installed): skipped"; exit 0; }

if [[ ${1:-} == --revert ]]; then
    systemctl disable "${units[@]}"; echo "NVIDIA sleep units disabled"; exit 0
fi
systemctl enable "${units[@]}"
echo "NVIDIA sleep units: $(systemctl is-enabled "${units[@]}" | sort -u | paste -sd/)"
