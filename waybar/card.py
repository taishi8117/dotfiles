"""What the bar's hover cards share (waybar/net, waybar/sys): the palette,
the "label  value" rows, sparklines, byte sizes and running a command."""
import subprocess

STONE, AKANE, KOKE = '#9A9284', '#D27C70', '#8FA07A'
BARS = '▁▂▃▄▅▆▇█'


def run(*cmd, timeout=5):
    """A command's output, or '' when it is missing, fails or hangs."""
    try:
        return subprocess.run(cmd, capture_output=True, text=True, timeout=timeout).stdout
    except (OSError, subprocess.TimeoutExpired):
        return ''


def esc(s):
    return s.replace('&', '&amp;').replace('<', '&lt;').replace('>', '&gt;')


def dim(s):
    return f"<span color='{STONE}'>{s}</span>"


def red(s):
    return f"<span color='{AKANE}'>{s}</span>"


def green(s):
    return f"<span color='{KOKE}'>{s}</span>"


def label(name, value):
    """One row of a card: the label in stone, padded to 8, then the value."""
    return f"{dim(f'{name:<8}')} {value}"


def spark(values):
    """A sparkline over the values, scaled to their peak; (line, peak)."""
    top = max(values, default=0)
    if top <= 0:
        return BARS[0] * len(values), 0
    return ''.join(BARS[min(7, int(v / top * 7.999))] for v in values), top


def compact(n):
    """Bytes as waybar's {bandwidth…BytesCompact}: 812B, 4.2kB, 10kB, 1.3MB."""
    for unit in ('B', 'kB', 'MB', 'GB'):
        if n < 999.5 or unit == 'GB':
            return f'{n:.1f}{unit}' if round(n, 1) < 10 and unit != 'B' else f'{n:.0f}{unit}'
        n /= 1000
