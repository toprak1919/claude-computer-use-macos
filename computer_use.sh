#!/bin/bash
# computer_use.sh — Lightweight computer use for Claude Code on macOS
# Usage:
#   ./computer_use.sh screenshot [file]
#   ./computer_use.sh click <x> <y>
#   ./computer_use.sh doubleclick <x> <y>
#   ./computer_use.sh rightclick <x> <y>
#   ./computer_use.sh type <text>
#   ./computer_use.sh key <key_combo>        (e.g. "command+a", "return", "command+shift+s")
#   ./computer_use.sh move <x> <y>
#   ./computer_use.sh drag <x1> <y1> <x2> <y2>
#   ./computer_use.sh scroll <direction> [amount]  (up/down/left/right, amount default 3)
#   ./computer_use.sh cursor                 (get current cursor position)

set -e

ACTION="${1:?Usage: computer_use.sh <action> [args...]}"
shift

SCREENSHOT_DIR="/tmp/claude_screenshots"
mkdir -p "$SCREENSHOT_DIR"

case "$ACTION" in
  screenshot)
    FILE="${1:-$SCREENSHOT_DIR/screen_$(date +%s).png}"
    screencapture -x "$FILE"
    echo "$FILE"
    ;;

  click)
    X="${1:?x coordinate required}" Y="${2:?y coordinate required}"
    osascript -e "
      tell application \"System Events\"
        click at {${X}, ${Y}}
      end tell
    " 2>/dev/null || \
    python3 -c "
import subprocess, sys
subprocess.run(['osascript', '-e', '''
  do shell script \"
    /usr/bin/python3 -c \\\"
import Quartz
point = Quartz.CGPointMake(${X}, ${Y})
event = Quartz.CGEventCreateMouseEvent(None, Quartz.kCGEventLeftMouseDown, point, Quartz.kCGMouseButtonLeft)
Quartz.CGEventPost(Quartz.kCGHIDEventTap, event)
event = Quartz.CGEventCreateMouseEvent(None, Quartz.kCGEventLeftMouseUp, point, Quartz.kCGMouseButtonLeft)
Quartz.CGEventPost(Quartz.kCGHIDEventTap, event)
\\\"
  \"
'''])
"
    echo "clicked at ${X},${Y}"
    ;;

  doubleclick)
    X="${1:?x coordinate required}" Y="${2:?y coordinate required}"
    python3 -c "
import Quartz, time
point = Quartz.CGPointMake(${X}, ${Y})
for click_count in [1, 2]:
    event = Quartz.CGEventCreateMouseEvent(None, Quartz.kCGEventLeftMouseDown, point, Quartz.kCGMouseButtonLeft)
    Quartz.CGEventSetIntegerValueField(event, Quartz.kCGMouseEventClickState, click_count)
    Quartz.CGEventPost(Quartz.kCGHIDEventTap, event)
    event = Quartz.CGEventCreateMouseEvent(None, Quartz.kCGEventLeftMouseUp, point, Quartz.kCGMouseButtonLeft)
    Quartz.CGEventSetIntegerValueField(event, Quartz.kCGMouseEventClickState, click_count)
    Quartz.CGEventPost(Quartz.kCGHIDEventTap, event)
    time.sleep(0.05)
"
    echo "double-clicked at ${X},${Y}"
    ;;

  rightclick)
    X="${1:?x coordinate required}" Y="${2:?y coordinate required}"
    python3 -c "
import Quartz
point = Quartz.CGPointMake(${X}, ${Y})
event = Quartz.CGEventCreateMouseEvent(None, Quartz.kCGEventRightMouseDown, point, Quartz.kCGMouseButtonRight)
Quartz.CGEventPost(Quartz.kCGHIDEventTap, event)
event = Quartz.CGEventCreateMouseEvent(None, Quartz.kCGEventRightMouseUp, point, Quartz.kCGMouseButtonRight)
Quartz.CGEventPost(Quartz.kCGHIDEventTap, event)
"
    echo "right-clicked at ${X},${Y}"
    ;;

  type)
    TEXT="${1:?text required}"
    osascript -e "tell application \"System Events\" to keystroke \"${TEXT}\""
    echo "typed: ${TEXT}"
    ;;

  key)
    KEY_COMBO="${1:?key combo required}"
    # Parse key combos like "command+a", "command+shift+s", "return"
    python3 -c "
import subprocess
combo = '${KEY_COMBO}'.lower()
parts = combo.split('+')
key = parts[-1]
modifiers = parts[:-1]

modifier_map = {
    'command': 'command down', 'cmd': 'command down',
    'shift': 'shift down',
    'option': 'option down', 'alt': 'option down',
    'control': 'control down', 'ctrl': 'control down',
}

key_map = {
    'return': 'return', 'enter': 'return',
    'tab': 'tab', 'escape': 'escape', 'esc': 'escape',
    'delete': 'delete', 'backspace': 'delete',
    'space': 'space',
    'up': 'up arrow', 'down': 'down arrow',
    'left': 'left arrow', 'right': 'right arrow',
}

using_clause = ''
if modifiers:
    mod_strs = [modifier_map.get(m, m + ' down') for m in modifiers]
    using_clause = ' using {' + ', '.join(mod_strs) + '}'

if key in key_map:
    script = f'tell application \"System Events\" to key code {{}}{using_clause}'
    # Use keystroke for special keys
    script = f'tell application \"System Events\" to key code (key code of {key_map[key]}){using_clause}'
    # Simpler approach
    subprocess.run(['osascript', '-e',
        f'tell application \"System Events\" to keystroke (ASCII character 0)'])
else:
    script = f'tell application \"System Events\" to keystroke \"{key}\"{using_clause}'

subprocess.run(['osascript', '-e', script])
"
    echo "pressed: ${KEY_COMBO}"
    ;;

  move)
    X="${1:?x coordinate required}" Y="${2:?y coordinate required}"
    python3 -c "
import Quartz
point = Quartz.CGPointMake(${X}, ${Y})
event = Quartz.CGEventCreateMouseEvent(None, Quartz.kCGEventMouseMoved, point, Quartz.kCGMouseButtonLeft)
Quartz.CGEventPost(Quartz.kCGHIDEventTap, event)
"
    echo "moved to ${X},${Y}"
    ;;

  drag)
    X1="${1:?x1 required}" Y1="${2:?y1 required}" X2="${3:?x2 required}" Y2="${4:?y2 required}"
    python3 -c "
import Quartz, time
start = Quartz.CGPointMake(${X1}, ${Y1})
end = Quartz.CGPointMake(${X2}, ${Y2})
event = Quartz.CGEventCreateMouseEvent(None, Quartz.kCGEventLeftMouseDown, start, Quartz.kCGMouseButtonLeft)
Quartz.CGEventPost(Quartz.kCGHIDEventTap, event)
time.sleep(0.1)
steps = 20
for i in range(1, steps + 1):
    x = ${X1} + (${X2} - ${X1}) * i / steps
    y = ${Y1} + (${Y2} - ${Y1}) * i / steps
    point = Quartz.CGPointMake(x, y)
    event = Quartz.CGEventCreateMouseEvent(None, Quartz.kCGEventLeftMouseDragged, point, Quartz.kCGMouseButtonLeft)
    Quartz.CGEventPost(Quartz.kCGHIDEventTap, event)
    time.sleep(0.01)
event = Quartz.CGEventCreateMouseEvent(None, Quartz.kCGEventLeftMouseUp, end, Quartz.kCGMouseButtonLeft)
Quartz.CGEventPost(Quartz.kCGHIDEventTap, event)
"
    echo "dragged from ${X1},${Y1} to ${X2},${Y2}"
    ;;

  scroll)
    DIR="${1:?direction required (up/down/left/right)}"
    AMOUNT="${2:-3}"
    python3 -c "
import Quartz
dx, dy = 0, 0
if '${DIR}' == 'up': dy = ${AMOUNT}
elif '${DIR}' == 'down': dy = -${AMOUNT}
elif '${DIR}' == 'left': dx = ${AMOUNT}
elif '${DIR}' == 'right': dx = -${AMOUNT}
event = Quartz.CGEventCreateScrollWheelEvent(None, Quartz.kCGScrollEventUnitLine, 2, dy, dx)
Quartz.CGEventPost(Quartz.kCGHIDEventTap, event)
"
    echo "scrolled ${DIR} by ${AMOUNT}"
    ;;

  cursor)
    python3 -c "
import Quartz
loc = Quartz.NSEvent.mouseLocation()
screen = Quartz.NSScreen.mainScreen().frame()
print(f'{int(loc.x)},{int(screen.size.height - loc.y)}')
"
    ;;

  *)
    echo "Unknown action: $ACTION"
    echo "Available: screenshot, click, doubleclick, rightclick, type, key, move, drag, scroll, cursor"
    exit 1
    ;;
esac
