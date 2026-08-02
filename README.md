# methodbyte-system-tools

A collection of Bash scripts for automating system administration tasks on Linux.

The project started as a collection of personal utilities but is evolving into a reusable toolkit for managing Linux systems, devices and virtual machines.

## Current Features

- 📱 Android phone backups (Samsung MTP)
- 📚 Kindle sync and book conversion (planned)
- 🎥 Video merging utilities (planned)
- 🖥️ System health reporting (planned)
- 🔋 Battery and hardware diagnostics (planned)
- 📶 Network and Wi-Fi diagnostics (planned)
- 🔵 Bluetooth troubleshooting tools (planned)
- 💾 VirtualBox management (planned)

## Project Goals

- Automate repetitive administration tasks.
- Improve reliability through logging and error handling.
- Learn Bash scripting and Linux system administration.
- Build a toolkit that can be reused across multiple Linux machines.

## Current Structure

```
methodbyte-sys/
├── bin/
├── config/
├── docs/
├── lib/
├── logs/
└── scripts/
```

## Current Scripts

### android-backup.sh

Creates incremental backups of an Android phone connected via MTP.

Features:

- Automatic phone detection
- Timestamped backups
- rsync-based incremental copies
- Progress display
- Logging
- Gracefully skips missing folders

## Future Roadmap

- [ ] Unified `mbs` command
- [ ] Bluetooth repair utility
- [ ] System health dashboard
- [ ] VirtualBox helper tools
- [ ] Kindle sync
- [ ] FFmpeg helpers
- [ ] Automatic scheduled backups
- [ ] Configuration file support

---

This project is developed as part of my journey into Linux system administration, automation and cybersecurity.
