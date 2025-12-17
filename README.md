# BitLocker Control – Unified CLI/TUI + GUI (Windows 10 / 11)

This repository provides **explicit, reversible control** over **BitLocker / Device Encryption**.
It is designed for **VM-safe testing**, **migration scenarios**, and **physical PCs**.

## Features

- Unified CLI/TUI script with interactive menu
- Compatible with `irm <url> | iex`
- GUI WinForms version
- Automatic system drive detection
- Automatic Recovery Key export on enable
- File-based logging
- Safe test mode (Enable -> Disable)

---

## Files

- `bitlocker-control.ps1` – CLI/TUI + automation
- `bitlocker-control-gui.ps1` – GUI (WinForms)

---

## Run without downloading (recommended)

### CLI / TUI

```powershell
irm https://raw.githubusercontent.com/fernandoalbino/disable-bitlocker-windows11/main/bitlocker-control.ps1 | iex
```

### GUI

```powershell
irm https://raw.githubusercontent.com/fernandoalbino/disable-bitlocker-windows11/main/bitlocker-control-gui.ps1 | iex
```

---

## Local usage

```powershell
.\bitlocker-control.ps1
```

Automation:

```powershell
.\bitlocker-control.ps1 -Mode enable
.\bitlocker-control.ps1 -Mode disable -Force
```

---

## Recovery Key

When enabling BitLocker, a **new recovery key** is generated and automatically exported to:

```
C:\ProgramData\BitLocker-Recovery\recovery-key-YYYY-MM-DD_HH-MM-SS.txt
```

Store this key securely.

---

## Safe VM testing

Use **Test mode** or run Enable -> Disable **without reboot** to avoid lockout.

---

## License

MIT
