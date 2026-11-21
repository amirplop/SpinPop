from pathlib import Path

root = Path("SPIN_POP")

def replace(rel, old, new):
    p = root / rel
    s = p.read_text()
    if old not in s:
        raise RuntimeError(f"Expected code not found in {rel}: {old[:80]}")
    p.write_text(s.replace(old, new))
    print("Patched", rel)

replace("assets/textures/icon.gd", "@tool\nfunc _ready()", "func _ready()")
replace("ui/StyledButton.gd", "\t\tnormal.shadow_color =", "\tnormal.shadow_color =")
replace("scenes/Settings.gd", "OS.set_clipboard(data)", "DisplayServer.clipboard_set(data)")
replace("tests/test_cascades.gd", '\nend\n\nfunc _find_tile(', '\n\nfunc _find_tile(')
