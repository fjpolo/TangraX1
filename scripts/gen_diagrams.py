#!/usr/bin/env python3
"""
NegraX1 Verilog Block Diagram Generator
Scans rtl/**/*.v and generates:
  - Per-module Mermaid block diagrams in docs/diagrams/<module>.md
  - Top-level hierarchy diagram in docs/diagrams/top.md
  - Index in docs/diagrams/README.md
  - Optional Yosys+Graphviz SVGs in docs/diagrams/svg/ when --svg is passed
"""

import argparse
import os
import re
import shutil
import subprocess


VERILOG_KEYWORDS = {
    "module", "endmodule", "input", "output", "inout", "wire", "reg", "logic",
    "parameter", "localparam", "integer", "genvar", "assign", "always",
    "initial", "begin", "end", "if", "else", "case", "endcase", "default",
    "for", "generate", "endgenerate", "function", "endfunction", "task",
    "endtask", "posedge", "negedge", "or", "and", "not", "wire", "signed",
}


def strip_comments(text):
    text = re.sub(r"/\*.*?\*/", "", text, flags=re.DOTALL)
    text = re.sub(r"//.*", "", text)
    return text


def parse_verilog_file(filepath):
    with open(filepath, "r", encoding="utf-8") as f:
        raw = f.read()

    clean = strip_comments(raw)
    # Remove preprocessor directives for structural parsing
    clean_no_pp = "\n".join(
        line for line in clean.splitlines() if not line.lstrip().startswith("`")
    )

    modules = []
    mod_pattern = re.compile(
        r"\bmodule\s+([A-Za-z_]\w*)\s*(?:#\s*\((.*?)\))?\s*\((.*?)\)\s*;(.*?)\bendmodule\b",
        flags=re.DOTALL,
    )

    for m in mod_pattern.finditer(clean_no_pp):
        mod_name = m.group(1)
        port_block = m.group(3)
        body = m.group(4)

        inputs = []
        outputs = []
        inouts = []

        port_re = re.compile(
            r"^\s*(input|output|inout)\s+(?:wire|reg|logic)?\s*(?:signed\s*)?(\[[^\]]+\])?\s*([A-Za-z_]\w*)\s*$"
        )
        for raw_port in port_block.split(","):
            pm = port_re.match(raw_port)
            if not pm:
                continue
            direction = pm.group(1)
            width = pm.group(2).strip() if pm.group(2) else "1b"
            n = pm.group(3).strip()
            entry = (n, width)
            if direction == "input":
                inputs.append(entry)
            elif direction == "output":
                outputs.append(entry)
            else:
                inouts.append(entry)

        # Find submodule instantiations in body
        insts = []
        inst_re = re.compile(
            r"(?:^|\n|;)\s*([A-Za-z_]\w*)\s+(?:#\s*\((?:[^()]|\([^()]*\))*\)\s*)?([A-Za-z_]\w*)\s*\(\s*\.",
            flags=re.DOTALL,
        )
        for im in inst_re.finditer(body):
            mtype = im.group(1)
            iname = im.group(2)
            if mtype not in VERILOG_KEYWORDS and iname not in VERILOG_KEYWORDS:
                insts.append((mtype, iname))

        modules.append({
            "name": mod_name,
            "file": filepath,
            "inputs": inputs,
            "outputs": outputs,
            "inouts": inouts,
            "insts": insts,
        })

    return modules


def safe_id(prefix, name):
    return f"{prefix}_{re.sub(r'[^A-Za-z0-9_]', '_', name)}"


def render_module_mermaid(mod, all_mods):
    lines = ["```mermaid", "flowchart LR"]

    if mod["inputs"]:
        lines.append("    subgraph IN[\"Inputs\"]")
        for name, width in mod["inputs"]:
            nid = safe_id("in", name)
            lines.append(f"        {nid}[\"{name} ({width})\"]")
        lines.append("    end")

    lines.append(f"    subgraph CORE[\"{mod['name']}\"]")
    if mod["insts"]:
        for mtype, iname in mod["insts"]:
            iid = safe_id("inst", iname)
            lines.append(f"        {iid}[\"{iname} : {mtype}\"]")
        # Show internal daisy/peer hint if known
        if len(mod["insts"]) > 1:
            for idx in range(len(mod["insts"]) - 1):
                a = safe_id("inst", mod["insts"][idx][1])
                b = safe_id("inst", mod["insts"][idx + 1][1])
                lines.append(f"        {a} <--> {b}")
    else:
        cid = safe_id("mod", mod["name"])
        lines.append(f"        {cid}[\"{mod['name']} RTL Logic\"]")
    lines.append("    end")

    if mod["outputs"] or mod["inouts"]:
        lines.append("    subgraph OUT[\"Outputs\"]")
        for name, width in mod["outputs"] + mod["inouts"]:
            oid = safe_id("out", name)
            lines.append(f"        {oid}[\"{name} ({width})\"]")
        lines.append("    end")

    target_node = safe_id("inst", mod["insts"][0][1]) if mod["insts"] else safe_id("mod", mod["name"])
    last_node = safe_id("inst", mod["insts"][-1][1]) if mod["insts"] else safe_id("mod", mod["name"])

    for name, _ in mod["inputs"]:
        lines.append(f"    {safe_id('in', name)} --> {target_node}")
    for name, _ in mod["outputs"] + mod["inouts"]:
        lines.append(f"    {last_node} --> {safe_id('out', name)}")

    lines.append("```")
    return "\n".join(lines)


def render_hierarchy_mermaid(top_mod, all_mods):
    lines = ["```mermaid", "flowchart TD"]
    visited = set()

    def walk(mod_name):
        if mod_name in visited or mod_name not in all_mods:
            return
        visited.add(mod_name)
        mod = all_mods[mod_name]
        for mtype, iname in mod["insts"]:
            lines.append(f"    {mod_name}[\"{mod_name}\"] --> {mtype}[\"{iname} : {mtype}\"]")
            walk(mtype)

    walk(top_mod["name"])
    lines.append("```")
    return "\n".join(lines)


def generate_yosys_svg(mod, rtl_files, rtl_inc, svg_dir):
    if not shutil.which("yosys") or not shutil.which("dot"):
        return False
    os.makedirs(svg_dir, exist_ok=True)
    ys_cmd = (
        f"read_verilog -sv -I{rtl_inc} {' '.join(rtl_files)}; "
        f"hierarchy -check -top {mod['name']}; proc; opt; "
        f"show -format svg -prefix {os.path.join(svg_dir, mod['name'])} {mod['name']}"
    )
    res = subprocess.run(["yosys", "-q", "-p", ys_cmd], capture_output=True, text=True)
    return res.returncode == 0


def main():
    parser = argparse.ArgumentParser(description="Generate block diagrams for all Verilog modules")
    parser.add_argument("--svg", action="store_true", help="Also generate Yosys+Graphviz SVGs if available")
    args = parser.parse_args()

    repo_root = os.path.abspath(os.path.join(os.path.dirname(__file__), ".."))
    rtl_dir = os.path.join(repo_root, "rtl")
    rtl_inc = os.path.join(rtl_dir, "soc")
    out_dir = os.path.join(repo_root, "docs", "diagrams")
    svg_dir = os.path.join(out_dir, "svg")
    os.makedirs(out_dir, exist_ok=True)

    rtl_files = []
    for root, _, files in os.walk(rtl_dir):
        for fn in sorted(files):
            if fn.endswith(".v"):
                rtl_files.append(os.path.join(root, fn))
    rtl_files.sort()

    all_mods = {}
    for fp in rtl_files:
        for mod in parse_verilog_file(fp):
            all_mods[mod["name"]] = mod

    index_lines = [
        "# NegraX1 RTL Block Diagrams",
        "",
        "| Module | Source | Inputs | Outputs | Submodules | Diagram |",
        "| :--- | :--- | :---: | :---: | :---: | :--- |",
    ]

    for name in sorted(all_mods.keys()):
        mod = all_mods[name]
        rel_src = os.path.relpath(mod["file"], repo_root)
        md_path = os.path.join(out_dir, f"{name}.md")

        parts = [
            f"# `{name}` Block Diagram",
            "",
            f"- **Source:** `{rel_src}`",
            f"- **Inputs:** {len(mod['inputs'])} | **Outputs:** {len(mod['outputs'])} | **Submodules:** {len(mod['insts'])}",
            "",
            "## Block Diagram",
            "",
            render_module_mermaid(mod, all_mods),
            "",
        ]

        if mod["insts"]:
            parts.extend([
                "## Module Hierarchy",
                "",
                render_hierarchy_mermaid(mod, all_mods),
                "",
            ])

        if args.svg and generate_yosys_svg(mod, rtl_files, rtl_inc, svg_dir):
            parts.extend([
                "## Yosys Schematic",
                "",
                f"![{name} schematic](svg/{name}.svg)",
                "",
            ])

        with open(md_path, "w", encoding="utf-8") as f:
            f.write("\n".join(parts))

        index_lines.append(
            f"| `{name}` | `{rel_src}` | {len(mod['inputs'])} | {len(mod['outputs'])} | {len(mod['insts'])} | [{name}.md]({name}.md) |"
        )
        print(f"Generated: {os.path.relpath(md_path, repo_root)}")

    readme_path = os.path.join(out_dir, "README.md")
    with open(readme_path, "w", encoding="utf-8") as f:
        f.write("\n".join(index_lines) + "\n")
    print(f"Generated: {os.path.relpath(readme_path, repo_root)}")


if __name__ == "__main__":
    main()
