# Bash CPU Monitor

A lightweight CPU usage monitor written in Bash. It reads CPU statistics directly from `/proc/stat` and displays the utilization of each logical CPU as a live updating progress bar in the terminal.

## Features

* Live per-core CPU utilization
* Reads directly from `/proc/stat`
* Colorized output (can be disabled)
* Uses the terminal's alternate screen buffer
* Automatically restores the terminal on exit
* No external dependencies beyond a standard Linux system

## Requirements

* Bash 4.0 or newer
* Linux (requires `/proc/stat`)

## Usage

Make the script executable:

```bash
chmod +x cpu.sh
```

Run it:

```bash
./cpu.sh
```

To disable colors:

```bash
NO_COLOR=1 ./cpu.sh
```

Stop the monitor with:

```text
Ctrl+C
```

## How it Works

1. Reads CPU statistics from `/proc/stat`.
2. Stores two snapshots one second apart.
3. Calculates the difference between busy and idle time.
4. Computes the CPU utilization percentage.
5. Displays the result as a progress bar for each CPU core.

## Terminal Features

* Uses the alternate screen buffer so the terminal is restored after exit.
* Hides the cursor while running.
* Restores the cursor automatically when the program exits.

## Project Structure

```
cpu.sh
```

Everything is contained in a single Bash script.

## License

This project is released under the MIT License.

