import os
import shutil

ROOT = "."
DEST_DIR = r"D:\Proyectos\Obsidian\Cerebro\001 - Proyectos\006 - Nombres"  # Cambia esto a la carpeta en concreto que quieras
FILENAME = "contexto_proyecto.md"

EXCLUDE_DIRS = {
    ".dart_tool",
    ".git",
    "build",
    ".idea",
    ".vscode",
    "android",
    "ios",
    "linux",
    "macos",
    "windows",
    "web",
    os.path.normpath(DEST_DIR),  # Evita escanear la carpeta de salida si está dentro de ROOT
}
INCLUDE_EXTS = {".dart", ".yaml"}

lines = ["# Proyecto Dart/Flutter\n", "## Estructura de carpetas\n", "```text"]

for dirpath, dirnames, filenames in os.walk(ROOT):
    dirnames[:] = sorted(d for d in dirnames if d not in EXCLUDE_DIRS)
    level = dirpath.replace(ROOT, "").count(os.sep)
    indent = "  " * level
    folder_name = os.path.basename(os.path.abspath(dirpath)) if level == 0 else os.path.basename(dirpath)
    lines.append(f"{indent}{folder_name}/")
    subindent = "  " * (level + 1)
    for f in sorted(filenames):
        if os.path.splitext(f)[1] in INCLUDE_EXTS or f == "pubspec.yaml":
            lines.append(f"{subindent}{f}")

lines.append("```\n\n## Código fuente\n")

for dirpath, dirnames, filenames in os.walk(ROOT):
    dirnames[:] = sorted(d for d in dirnames if d not in EXCLUDE_DIRS)
    for f in sorted(filenames):
        ext = os.path.splitext(f)[1]
        if ext in INCLUDE_EXTS or f == "pubspec.yaml":
            rel_path = os.path.normpath(os.path.join(dirpath, f))
            lang = "yaml" if ext == ".yaml" else "dart"
            with open(os.path.join(dirpath, f), "r", encoding="utf-8") as file_obj:
                content = file_obj.read()
            lines.append(f"### `{rel_path}`\n\n```{lang}\n{content}\n```\n")

# 1. Asegurar que la carpeta de destino existe
os.makedirs(DEST_DIR, exist_ok=True)

base_name, ext = os.path.splitext(FILENAME)
dest_file = os.path.join(DEST_DIR, FILENAME)
old_file = os.path.join(DEST_DIR, f"{base_name}_old{ext}")
temp_file = os.path.join(DEST_DIR, f".{base_name}.tmp{ext}")

# 2. Escribir primero el nuevo contenido en un archivo temporal dentro de DEST_DIR
with open(temp_file, "w", encoding="utf-8") as out:
    out.write("\n".join(lines))

# 3. Si ya existe el archivo destino, renombrarlo a *_old.md
if os.path.exists(dest_file):
    os.replace(dest_file, old_file)

# 4. Mover/renombrar el archivo nuevo al nombre definitivo
shutil.move(temp_file, dest_file)