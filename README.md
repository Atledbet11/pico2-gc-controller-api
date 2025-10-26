# Controller API (Go)

Cross‑platform library and CLI that communicates with the Pico 2 firmware over USB CDC (or UART) using a length‑prefixed JSON protocol.

- **Language:** Go (static binaries, cross‑platform, great concurrency)
- **Serial lib:** `go.bug.st/serial`
- **CLI:** simple `gcpctl` tool to ping and query status

## Quick start

## initialization 
# Windows
powershell -NoProfile -ExecutionPolicy Bypass -File .\tools\bootstrap-go.ps1
# Linux
./tools/bootstrap-go.sh

## Building
# Windows
powershell -NoProfile -ExecutionPolicy Bypass -File tools\build-go.ps1
# Linux
./tools/build-go.sh

## Execution
# Windows
.\bin\gcpctl.exe --scan
# Linux
./bin/gcpctl --scan

## OLD _ PROBABLY REMOVING

```bash
# Ensure Go 1.21+
cd cmd/gcpctl
go run . ping --port COM5        # Windows example
go run . ping --port /dev/ttyACM0  # Linux example
```

Build binaries:
```bash
go build -o gcpctl .
```

## Layout
- `pkg/controllerapi` – library for opening the port and exchanging messages
- `cmd/gcpctl` – CLI using the library
- `docs/protocol.md` – shared spec (mirrors firmware repo)

## Notes
- Use the same framing as the firmware (4‑byte big‑endian length + JSON).
- Default baud used by some drivers is ignored for USB CDC, but a value must be set; 115200 is fine.
