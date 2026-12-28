"""Exercise the public package in a temporary local registry, with no downloads."""

import argparse
import json
from pathlib import Path
import shutil
import subprocess
import tempfile
import tomllib


ROOT = Path(__file__).resolve().parents[1]
PACKAGE = tomllib.loads((ROOT / "typst.toml").read_text(encoding="utf8"))["package"]
SPEC = f'@local/{PACKAGE["name"]}:{PACKAGE["version"]}'


def stage(packages):
    dest = packages / "local" / PACKAGE["name"] / PACKAGE["version"]
    for folder in ("src", "docs"):
        shutil.copytree(ROOT / folder, dest / folder)
    for name in ("typst.toml", PACKAGE["entrypoint"], "LICENSE", "README.md", "README.zh-CN.md"):
        shutil.copyfile(ROOT / name, dest / name)
    return dest


def compile_doc(compiler, packages, folder, source, mode="review"):
    cmd = [compiler, "compile", "--package-path", str(packages), "--ignore-system-fonts",
           "--input", "fonts=builtin", "--input", f"mode={mode}", "-", str(packages.parent / "test.pdf")]
    result = subprocess.run(cmd, cwd=folder, input=source, capture_output=True, text=True)
    if result.returncode or result.stderr:
        raise SystemExit(f"{folder.name} ({mode})\n{result.stderr}")


def templates(compiler, packages, checkout):
    # Exercise each template's real configuration against the checkout under
    # test, even if the template still bundles an older amsthmst version.
    rows = json.loads((checkout / "universe/catalog.json").read_text(encoding="utf8"))
    for row in rows:
        name = row["venue"].lower()
        folder = shutil.copytree(checkout / name, packages.parent / name,
                                 ignore=shutil.ignore_patterns("amsthmst"))
        layout = folder / "lib.typ"
        code = layout.read_text(encoding="utf8")
        if '"amsthmst/lib.typ"' not in code:
            raise SystemExit(f"{name}: expected a template using amsthmst")
        layout.write_text(code.replace('"amsthmst/lib.typ"', f'"{SPEC}"'), encoding="utf8")
        main = (folder / "main.typ").read_text(encoding="utf8")
        include = '#include "paper.typ"'
        if main.count(include) != 1:
            raise SystemExit(f"{name}: unexpected main.typ structure")
        main = main.replace(include, include + """
#import "lib.typ": theorem, proof, qedhere
= Parity
#theorem[Parity][Twice any integer is even.] <thm:even>
#proof[Write the integer as $a$. Then $ 2 a = a + a. #qedhere $]
Apply @thm:even with $a=3$.
""")
        for mode in ("review", "final"):
            compile_doc(compiler, packages, folder, main, mode)
        print("PASS", name, "review + final")


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--typst", default="typst", help="Typst compiler path")
    parser.add_argument("--templates", type=Path, help="ML-conference-template-Typst checkout")
    parser.add_argument("--checker", help="optional path to typst-package-check")
    args = parser.parse_args()
    compiler = shutil.which(args.typst)
    if not compiler:
        parser.error("Typst executable not found")
    with tempfile.TemporaryDirectory(prefix="amsthmst-") as tmp:
        packages = Path(tmp) / "packages"
        bundle = stage(packages)
        for directory in ("tests", "examples"):
            for path in sorted((ROOT / directory).glob("*.typ")):
                code = path.read_text(encoding="utf8").replace('"../lib.typ"', f'"{SPEC}"')
                print("Testing", path.name, flush=True)
                compile_doc(compiler, packages, Path(tmp), code)
        if args.templates:
            templates(compiler, packages, args.templates)
        if args.checker:
            subprocess.run([args.checker, "check", "--offline", "--ignore-system-fonts",
                            "--package-path", packages, "--package-cache-path", "unset", bundle], check=True)
    print("All checks passed.")


if __name__ == "__main__":
    main()
