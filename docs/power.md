# Per-host power settings

> 对应：`nixos/shared/power.nix`、`nixos/hosts/zz2/default.nix`

`nixos/shared/power.nix` applies display brightness and refresh-rate changes
on AC/battery switches. The option defaults are intentionally `null` — a host
opts in by setting values. zz2 sets its 3200x2000 panel values in
`nixos/hosts/zz2/default.nix`; zz leaves them unset.

```nix
laptop.display = {
  output = "BOE NS160MZ0-M00 0x00000075";
  variableRefreshRate = true;
  backlight = "intel_backlight";
  brightnessAC = 496;
  brightnessBattery = 150;
  modeAC = "3200x2000@165.000";
  modeBattery = "3200x2000@60.001";
};
```

`laptop.wifi.interface` opts into the same service toggling WiFi power saving
(off on AC, on on battery). zz2 sets it to `wlp0s20f3`.

## 登录前选定刷新率

`greetd` 启动前会读取 `/sys/class/power_supply/ADP1/online`，把
`/run/niri-panel.kdl` 链接到对应的 Nix 配置。登录界面和桌面的 niri 都优先
加载这个文件。接电时两者都从 165 Hz 开始，用电池时都从 60.001 Hz 开始。
登录后无需再切换一次刷新率。

插拔电源时，udev 触发 `power-state-change.service` 更新同一个链接，并设置
亮度、电源配置和 WiFi 省电。niri 会监视 include 指向的文件，链接目标变化时
自动重新加载。检查当前选择和实际模式可以用下面两条命令。

```bash
cat /run/niri-panel.kdl
niri msg outputs | grep -E '^Output|Current mode'
```

**内屏按硬件标识匹配。** Intel 和 NVIDIA 的探测顺序会改变接口名。zz2 的内屏
在 `eDP-1` 和 `eDP-2` 上都报告 `BOE NS160MZ0-M00 0x00000075`。换屏后需要
用 `niri msg outputs` 复核 `laptop.display.output`。niri 采用第一个匹配的
output 块，所以内屏配置必须排在 `dms/outputs.kdl` 前面，外屏仍由 DMS 管理。

**DMS 的自动显示器配置保持关闭。** `displayProfileAutoSelect` 会在 shell
启动时应用自己的配置，可能把电池上的 60 Hz 改回 165 Hz。
`lowerDisplayRefreshRateOnBattery` 也保持默认 `false`。用 IPC 检查运行中的
DMS，避免直接修改它会写回的 JSON 文件。

```bash
dms ipc call outputs status      # 期望 auto: off
dms ipc call outputs toggleAuto  # 仅在显示 on 时执行
```

**排查登录时的闪屏或状态栏缺失。** 旧的 `niri-display-power.service` 曾让
systemd 因启动顺序成环而丢弃 DMS 的启动任务。修正顺序后仍有一次从 60 Hz
切到 165 Hz 的闪屏，因此现在移除了该服务。Teams 和 Evolution 也等 DMS 就绪
后才启动。检查时留意 `ordering cycle`，即使验证命令返回 0 也要看输出。

```bash
systemd-analyze --user verify niri.service
journalctl -b -o short-monotonic --grep='picking mode|Dux Modular Shell|ordering cycle'
```

## 实测

zz2，电池，亮度 150/496，浏览器挂着：

| 状态 | 功耗 | 换算续航 |
|---|---|---|
| 165 Hz | 13.46 W | 7.3 h |
| 60 Hz | 9.52 W | 10.3 h |
| 60 Hz + 关掉模糊/动画 | 8.33 W | 11.7 h |
| 加上 Vulkan pin，Brave + Zed 轻量使用 | 7.30 W | 13.4 h |

数字是 `scripts/power-triage.sh` 采的（电池上跑，60 秒）。改完这条链之后要复核，
先拔电源，再 `./scripts/power-triage.sh 60`，看 `average draw` 和 `Current mode` 两行。

刷新率一项就是 **3.94 W**。这也是为什么这条链必须验证：按 60 Hz 做的预算，
如果脚本没生效，算出来的续航和实际差三个小时。
