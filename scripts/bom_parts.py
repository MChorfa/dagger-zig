#!/usr/bin/env python3
"""Add to the bill of materials what syft cannot see in this repository.

    scripts/bom_parts.py check              fail if scripts/bom-parts.json is out of date
    scripts/bom_parts.py refresh            read new or changed GitHub Actions (network)
    scripts/bom_parts.py syft REAL ARGS...  run syft, then complete its output

syft lists the GitHub Actions without licenses or hashes, and the vendored copy
of github.com/dagger/otel-go without a version.
"""
import hashlib
import io
import json
import re
import subprocess
import sys
import tempfile
from concurrent.futures import ThreadPoolExecutor
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
LIST = ROOT / "scripts" / "bom-parts.json"
ANY_USES = re.compile(r"""\buses["']?\s*:\s*(.*)""")
PINNED_USES = re.compile(r"([^@\s\"']+)@([0-9a-f]{40})\s+#\s*(v\S+)\s*")
# The SLSA generator verifies its own tag, so it is the one action that cannot be pinned to a commit.
SLSA_GENERATOR = "slsa-framework/slsa-github-generator/.github/workflows/generator_generic_slsa3.yml"
TAGGED_USES = re.compile(re.escape(SLSA_GENERATOR) + r"@(v\S+)\s*")
LICENSES = {
    "MIT": "permission is hereby granted, free of charge",
    "Apache-2.0": "apache license version 2.0",
    "MPL-2.0": "mozilla public license version 2.0",
}


def digest(files):
    """SHA-384 over path, NUL, content, NUL for each file, sorted by path."""
    h = hashlib.sha384()
    for path, data in sorted(files):
        h.update(path.encode() + b"\0" + data + b"\0")
    return h.hexdigest()


def tree(folder):
    return [(p.relative_to(folder).as_posix(), p.read_bytes()) for p in folder.rglob("*") if p.is_file()]


def license_of(name, text):
    flat = " ".join(re.sub(r"[^\w\s,.]", " ", text.lower()).replace(",", " , ").split()).replace(" , ", ", ")
    found = [key for key, words in LICENSES.items() if words in flat]
    if len(found) != 1:
        sys.exit(f"{name}: cannot tell the license, found {found} in {flat[:80]!r}. Put it in the list by hand")
    return found[0]


def repository(name):
    """owner/repo of an action, which may live in a subfolder."""
    return "/".join(name.split("/")[:2])


def git(folder, *args):
    return subprocess.run(["git", "-C", folder, *args], check=True, capture_output=True).stdout


def upstream(name, commit):
    """Every file at a commit. git refuses content that does not match the commit."""
    with tempfile.TemporaryDirectory() as tmp:
        git(tmp, "init", "-q")
        git(tmp, "-c", "fetch.fsckObjects=true", "fetch", "-q", "--depth=1",
            f"https://github.com/{repository(name)}", commit)
        entries = [e.split("\t", 1) for e in git(tmp, "ls-tree", "-r", "-z", commit).decode().split("\0")[:-1]]
        blobs = [(name, meta.split()[2]) for meta, name in entries if meta.split()[1] == "blob"]
        batch = subprocess.run(["git", "-C", tmp, "cat-file", "--batch"], check=True, capture_output=True,
                               input="".join(oid + "\n" for _, oid in blobs).encode())
        data, files = io.BytesIO(batch.stdout), []
        for name, _ in blobs:
            size = int(data.readline().split()[2])
            files.append((name, data.read(size)))
            data.read(1)
        return files


def used_actions():
    """Version and commit of each action. One that is not pinned is an error, not a skip."""
    found = {}
    for path in sorted((ROOT / ".github").rglob("*.y*ml")):
        for value in ANY_USES.findall(path.read_text()):
            pinned, tagged = PINNED_USES.fullmatch(value), TAGGED_USES.fullmatch(value)
            if value.startswith("./"):
                continue
            if pinned:
                name, commit, version = pinned.groups()
            elif tagged:
                name, commit, version = SLSA_GENERATOR, None, tagged[1]
            else:
                sys.exit(f"{path.name}: not pinned to a commit with a version comment: {value}")
            if found.setdefault(name, (version, commit)) != (version, commit):
                sys.exit(f"{name} is pinned in two different ways")
    return found


def check():
    parts, errors = json.loads(LIST.read_text()), []
    used, listed = used_actions(), parts["actions"]
    for name in sorted(listed.keys() | used.keys()):
        version, commit = used.get(name, (None, None))
        have = listed.get(name, {})
        if have.get("version") != version or commit not in (None, have.get("commit")):
            errors.append(f"{name}: the workflows and the list do not match. Run scripts/bom_parts.py refresh")
    vendored = parts["vendored"]
    if digest(tree(ROOT / vendored["folder"])) != vendored["sha384"]:
        errors.append(f"{vendored['folder']} has changed, so check which upstream version it is now")
    if errors:
        sys.exit("scripts/bom-parts.json is out of date:\n  " + "\n  ".join(errors))
    print(f"parts list matches: {len(listed)} actions and {vendored['name']}")


def refresh():
    parts, used = json.loads(LIST.read_text()), used_actions()
    old, wanted, new = parts["actions"], {}, {}
    for name, (version, commit) in used.items():
        entry = old.get(name, {})
        if entry.get("version") == version and commit in (None, entry.get("commit")):
            new[name] = entry
            continue
        if commit is None:
            url = f"https://github.com/{repository(name)}"
            refs = git(".", "ls-remote", url, f"refs/tags/{version}", f"refs/tags/{version}^{{}}").decode().split()
            commit = refs[-2]  # An annotated tag lists its commit last.
        wanted[name] = (version, commit)
    sources = sorted({(repository(name), commit) for name, (_, commit) in wanted.items()})
    with ThreadPoolExecutor(8) as pool:
        files = dict(zip(sources, pool.map(lambda source: upstream(*source), sources)))
    for name, (version, commit) in wanted.items():
        source = files[repository(name), commit]
        text = b"\n".join(d for n, d in source if re.fullmatch(r"licen[sc]e(\.\w+)?", n, re.I)).decode()
        known = old.get(name, {}).get("license")
        new[name] = {"commit": commit, "license": known or license_of(name, text), "sha384": digest(source),
                     "version": version}
    parts["actions"] = new
    LIST.write_text(json.dumps(parts, indent=2, sort_keys=True) + "\n")


def describe(comp, part, hash_of):
    known = part["license"] in LICENSES
    comp["licenses"] = [{"license": {"id" if known else "name": part["license"]}}]
    comp["hashes"] = [{"alg": "SHA-384", "content": part["sha384"]}]
    comp.setdefault("properties", []).append({"name": "dagger-zig:hash-of", "value": hash_of})


def enrich(bom):
    parts = json.loads(LIST.read_text())
    vendored = parts["vendored"]
    for comp in bom["components"]:
        name = comp["name"]
        if comp.get("purl", "").startswith("pkg:github/"):
            action = parts["actions"].get(name)
            if not action or action["version"] != comp["version"]:
                sys.exit(f"syft found {name} {comp.get('version')}, which is not in the list")
            describe(comp, action, f"source files at commit {action['commit']}, see scripts/bom_parts.py")
            comp["supplier"] = {"name": name.split("/")[0]}
        elif name == vendored["name"]:
            comp["version"] = vendored["version"]
            comp["purl"] = f"pkg:golang/{name}@{vendored['version']}"
            comp["pedigree"] = {"notes": vendored["changes"]}
            describe(comp, vendored, f"files in {vendored['folder']}, see scripts/bom_parts.py")
        elif name in parts["go_licenses"]:
            comp["licenses"] = [{"license": {"id": parts["go_licenses"][name]}}]


def syft(real, args):
    done = subprocess.run([real, *args])
    out = [a.split("=", 1)[1] for a in args if a.startswith("cyclonedx-json@1.7=")]
    if done.returncode or not out:
        sys.exit(done.returncode)
    path = Path(out[0])
    bom = json.loads(path.read_text())
    enrich(bom)
    path.write_text(json.dumps(bom))


if __name__ == "__main__":
    args = sys.argv[1:]
    if args == ["check"]:
        check()
    elif args == ["refresh"]:
        refresh()
    elif args[:1] == ["syft"] and len(args) > 1:
        syft(args[1], args[2:])
    else:
        sys.exit(__doc__)
