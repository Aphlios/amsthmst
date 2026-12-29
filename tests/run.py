"""Test the release import in an isolated preview registry."""

import argparse
import json
from pathlib import Path
import re
import shutil
import subprocess
import tempfile
import tomllib


ROOT = Path(__file__).resolve().parents[1]
PACKAGE = tomllib.loads((ROOT / "typst.toml").read_text(encoding="utf8"))["package"]
SPEC = f'@preview/{PACKAGE["name"]}:{PACKAGE["version"]}'


def stage(packages):
    dest = packages / "preview" / PACKAGE["name"] / PACKAGE["version"]
    for folder in ("src", "docs"):
        shutil.copytree(ROOT / folder, dest / folder)
    for name in ("typst.toml", PACKAGE["entrypoint"], "LICENSE", "README.md", "README.zh-CN.md"):
        shutil.copyfile(ROOT / name, dest / name)
    return dest


def compile_doc(compiler, packages, folder, source, mode="review", *, expected_error=None):
    cmd = [compiler, "compile", "--package-path", str(packages),
           "--package-cache-path", str(packages.parent / "cache"), "--ignore-system-fonts",
           "--input", "fonts=builtin", "--input", f"mode={mode}", "-", str(packages.parent / "test.pdf")]
    result = subprocess.run(cmd, cwd=folder, input=source, capture_output=True, text=True)
    if expected_error is not None:
        if not result.returncode or expected_error not in result.stderr:
            raise SystemExit(f"Expected {expected_error!r} for {source}\n{result.stderr}")
        return
    if result.returncode or result.stderr:
        raise SystemExit(f"{folder.name} ({mode})\n{result.stderr}")


def diagnostics(compiler, packages):
    preamble = f'#import "{SPEC}": *\n#show: amsthmst\n#theorem[Original.] <one>\n'
    cases = (
        ('#restate("one")', "expected a statement label"),
        ("#restate(<missing>)", "expected exactly one statement"),
        ("#lemma[Another.] <one>\n#restate(<one>)", "expected exactly one statement"),
        ("= Title <head>\n#defer-proof(<head>)[No.]", "not an amsthmst statement"),
        ("#defer-proof(<one>, typo: true)[No.]", "unknown proof option"),
        ("#print-proofs(<one>)", "no pending proof"),
        ("#print-proofs(restate: 1)", "restate must be true or false"),
    )
    for source, message in cases:
        compile_doc(compiler, packages, packages.parent, preamble + source, expected_error=message)
    print(f"PASS {len(cases)} diagnostics", flush=True)


def documentation(compiler, packages, archive):
    # Compile the published snippets unchanged, including both API guides.
    for path in sorted(archive.rglob("*.md")):
        blocks = re.findall(r"^```typst\n(.*?)^```$", path.read_text(encoding="utf8"), re.M | re.S)
        for index, source in enumerate(blocks, start=1):
            print(f"Testing {path.name} example {index}", flush=True)
            if f'#import "{SPEC}"' not in source:
                raise SystemExit(f"{path.name} example {index}: expected {SPEC}")
            compile_doc(compiler, packages, packages.parent, source)


def templates(compiler, packages, checkout):
    # Exercise each template's real configuration against the checkout under
    # test, even if the template still bundles an older amsthmst version.
    rows = json.loads((checkout / "universe/catalog.json").read_text(encoding="utf8"))
    manuscript = (ROOT / "tests/fixtures/manuscript.typ").read_text(encoding="utf8")
    appendix = (ROOT / "tests/fixtures/appendix.typ").read_text(encoding="utf8")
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
        marker = "// #show: appendix"
        if main.count(include) != 1 or main.count(marker) != 1:
            raise SystemExit(f"{name}: unexpected main.typ structure")
        extended = main.replace(include, include + "\n" + manuscript).replace(marker, appendix)
        for mode in ("review", "final"):
            compile_doc(compiler, packages, folder, main, mode)
            compile_doc(compiler, packages, folder, extended, mode)
        print("PASS", name, "review + final, original + appendix", flush=True)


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
        archive = stage(packages)
        documentation(compiler, packages, archive)
        diagnostics(compiler, packages)
        for directory in ("tests", "examples"):
            for path in sorted((ROOT / directory).glob("*.typ")):
                code = path.read_text(encoding="utf8").replace('"../lib.typ"', f'"{SPEC}"')
                print("Testing", path.name, flush=True)
                compile_doc(compiler, packages, Path(tmp), code)
        if args.templates:
            templates(compiler, packages, args.templates)
        if args.checker:
            subprocess.run([args.checker, "check", "--offline", "--ignore-system-fonts",
                            "--package-path", packages, "--package-cache-path", "unset", SPEC], check=True)
    print("All checks passed.")


if __name__ == "__main__":
    main()
