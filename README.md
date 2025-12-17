# BitLocker Control – Unified CLI (Windows 10 / 11)

This project provides **explicit, reversible and automation-friendly control** over **BitLocker / Device Encryption**.

It is intentionally **CLI-only by design**.

## Why CLI-only

A GUI implemented in PowerShell does **not** provide real isolation, lifecycle control or reliability when executed via:

```powershell
irm <url> | iex
```

A CLI/TUI approach is:
- More reliable
- Easier to audit
- Safer for automation
- VM and migration friendly
- Aligned with professional PowerShell best practices

---

## Features

- Unified CLI/TUI with interactive menu
- Fully compatible with `irm <url> | iex`
- Automation mode via `-Mode`
- Automatic system drive detection
- Automatic Recovery Key export on enable
- File-based logging
- Safe test mode (Enable -> Disable)
- Explicit confirmations (can be bypassed with `-Force`)

---

## File

- `bitlocker-control.ps1` – CLI/TUI script

---

## Run without downloading (recommended)

Open **PowerShell as Administrator** and run:

```powershell
irm https://raw.githubusercontent.com/fernandoalbino/bitlocker-control/main/bitlocker-control.ps1 | iex
```

---

## Local usage

```powershell
.\bitlocker-control.ps1
```

### Automation mode

```powershell
.\bitlocker-control.ps1 -Mode status
.\bitlocker-control.ps1 -Mode enable
.\bitlocker-control.ps1 -Mode disable -Force
.\bitlocker-control.ps1 -Mode test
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

For VM or lab environments:

- Use **Test mode**
- Do **not reboot** between enable and disable

This avoids any lockout scenarios.

---

## Logs

Each run creates a log file:

```
C:\ProgramData\BitLocker-Control\logs\
```

---

## Disclaimer

This software is provided **as is**, without warranty of any kind.
Use at your own risk.

---

## License

MIT
