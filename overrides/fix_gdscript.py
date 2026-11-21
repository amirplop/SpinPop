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

project = root / "project.godot"
config = project.read_text()
if "textures/vram_compression/import_etc2_astc=true" not in config:
    if "[rendering]\n" not in config:
        raise RuntimeError("Project rendering section not found")
    config = config.replace("[rendering]\n", "[rendering]\ntextures/vram_compression/import_etc2_astc=true\n", 1)
    project.write_text(config)
    print("Enabled Android ETC2/ASTC texture import")
