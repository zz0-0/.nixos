# dGPU runtime power on zz2

> 对应：`nixos/hosts/zz2/modules/gpu.nix`

Since 615 the driver probes in an `nv-probe` kthread. On Linux 7.3, kthreads
start with an empty nullfs root. Up to 620.73.04 the driver opened
`/sys/bus/pci/devices/<id>/config` during probe to decide whether runtime D3
was usable; the open failed, `/proc/driver/nvidia/gpus/*/power` said
`Runtime D3 status: Not supported`, and the RTX 5060 never left D0.

620.85.02 removed that sysfs config-file path: `nv_dynamic_power_available()`
only checks `pm_runtime` support and `nv_indicate_idle()` calls
`pm_runtime_put()` directly. The CachyOS `scoped_with_init_fs()` patch that
bridged the gap on 615 and 620.73 is therefore gone from the tree — it has no
code left to patch. If RTD3 regresses, adapt the fix to the new code path.

After switching and rebooting, verify at idle:

```bash
cat /sys/bus/pci/devices/0000:02:00.0/power/runtime_status
cat /sys/bus/pci/devices/0000:02:00.0/power/runtime_suspended_time
nvidia-smi --query-gpu=name,pstate,power.draw --format=csv
cat /proc/driver/nvidia/gpus/*/power
```
