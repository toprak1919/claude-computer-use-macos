# Claude Computer Use for macOS

A lightweight shell script that gives [Claude Code](https://claude.com/claude-code) native computer use capabilities on macOS — no Docker, no API keys, no sandbox.

## How it works

Claude Code is multimodal and can read images. This script provides mouse/keyboard control via macOS native APIs (Quartz CGEvents + AppleScript). Combined, Claude Code can:

1. **Screenshot** your screen (`screencapture`)
2. **See** the screenshot (Claude Code's `Read` tool supports images)
3. **Decide** what to do next
4. **Act** via mouse/keyboard commands
5. **Repeat**

This replicates the same agentic loop as Anthropic's [Computer Use API](https://platform.claude.com/docs/en/agents-and-tools/tool-use/computer-use-tool), but runs directly on your Mac.

## Requirements

- macOS
- Python 3 with `pyobjc-framework-Quartz`:
  ```bash
  pip3 install pyobjc-framework-Quartz
  ```
- Accessibility permissions for your terminal (System Settings > Privacy & Security > Accessibility)

## Usage

```bash
chmod +x computer_use.sh

# Screenshot
./computer_use.sh screenshot              # saves to /tmp/claude_screenshots/
./computer_use.sh screenshot output.png   # saves to specific file

# Mouse
./computer_use.sh click 500 300           # left click at x,y
./computer_use.sh doubleclick 500 300     # double click
./computer_use.sh rightclick 500 300      # right click
./computer_use.sh move 500 300            # move cursor
./computer_use.sh drag 100 200 400 500    # drag from (100,200) to (400,500)

# Keyboard
./computer_use.sh type "hello world"      # type text
./computer_use.sh key "command+a"         # key combo
./computer_use.sh key "return"            # single key

# Scroll
./computer_use.sh scroll down 5           # scroll down by 5
./computer_use.sh scroll up 3             # scroll up by 3

# Cursor position
./computer_use.sh cursor                  # prints current x,y
```

## Usage with Claude Code

In a Claude Code session, you can ask Claude to control your computer:

```
> take a screenshot and tell me what you see
> open YouTube and search for phonk music
> click on the first video
```

Claude will use `Bash` to run the script and `Read` to view screenshots, creating an autonomous computer use loop.

## How it differs from the Computer Use API

| | Computer Use API | This tool |
|---|---|---|
| **Runs in** | Docker container (sandboxed Ubuntu) | Directly on your Mac |
| **Auth** | API key or OAuth token | None needed |
| **Model** | Any Claude model via API | Claude Code (your subscription) |
| **Safety** | Isolated VM | Your actual desktop |
| **Tools** | `computer_20251124` API tool | Bash + Read (screenshot) |

## Security

This script controls your actual desktop. Be mindful that:
- Claude can see everything on your screen
- Mouse/keyboard actions affect your real environment
- There is no sandbox — actions are irreversible

## License

MIT
