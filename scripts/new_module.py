#!/usr/bin/env python3
"""
NegraX1 Module Template Creator
Adapted from https://github.com/fjpolo/FPGA_Project-Creator
Generates self-checking Icarus Verilog testbench and SymbiYosys (.sby) formal
verification templates for a given RTL module (without Gowin project files).
"""

import argparse
import os
import sys

SIM_RUN_SH = """#!/bin/bash
set -e
if [ -f "$HOME/oss-cad-suite/environment" ]; then
    source "$HOME/oss-cad-suite/environment"
fi

ROOT_DIR="$(cd "../../../.." && pwd)"
RTL_INC="-I$ROOT_DIR/rtl/soc"
RTL_SRCS="$ROOT_DIR/{rtl_rel_path}"

iverilog -g2012 -Wall $RTL_INC -o testbench testbench.v $RTL_SRCS
vvp testbench
"""

SIM_TB_V = """`timescale 1ns/1ps
`include "soc_config.vh"

module testbench;
    reg clk_sys = 1'b0;
    always #10 clk_sys = ~clk_sys;

    reg rst_sys_n;
    reg o_ce;

    // Verification convention: sample outputs only when o_ce is high
    always @(posedge clk_sys or negedge rst_sys_n) begin
        if (!rst_sys_n) o_ce <= 1'b0;
        else            o_ce <= ~o_ce;
    end

    // TODO: Instantiate {module_name} and add self-checking assertions

    integer err_cnt = 0;

    initial begin
        $dumpfile("dump.vcd");
        $dumpvars(0, testbench);
        rst_sys_n = 1'b0;
        repeat (4) @(posedge clk_sys);
        rst_sys_n = 1'b1;
        repeat (10) @(posedge clk_sys);

        if (err_cnt == 0) begin
            $display("=== {module_name}: PASS ===");
        end else begin
            $display("=== {module_name}: FAIL (%0d errors) ===", err_cnt);
            $fatal(1);
        end
        $finish;
    end
endmodule
"""

FORMAL_SBY = """[tasks]
bound
prf
cvr

[options]
bound:  mode bmc
bound:  depth 16
prf:    mode prove
prf:    depth 8
cvr:    mode cover
cvr:    depth 32

[engines]
bound:  smtbmc z3
prf:    smtbmc z3
cvr:    smtbmc z3

[script]
read_verilog -sv -I../../../../rtl/soc -D{macro_name} -formal {module_name}_formal.v
prep -top {module_name}

[files]
{module_name}_formal.v
../../../../rtl/soc/soc_config.vh
"""

FORMAL_PROPERTIES_V = """`ifdef FORMAL
`define ASSERT assert
`ifdef {macro_name}
`define ASSUME assume
`else
`define ASSUME assert
`endif

    reg f_past_valid;
    initial f_past_valid = 1'b0;
    always @(posedge clk_sys)
        f_past_valid <= 1'b1;

    // Reset assumption
    always @(posedge clk_sys) begin
        if (!f_past_valid)
            `ASSUME(!rst_sys_n);
    end

    // TODO: Add BMC, induction, and cover properties for {module_name}

`endif
"""

FORMAL_RUN_SH = """#!/bin/bash
set -e
if [ -f "$HOME/oss-cad-suite/environment" ]; then
    source "$HOME/oss-cad-suite/environment"
fi

ROOT_DIR="$(cd "../../../.." && pwd)"
ORIGINAL_FILE="$ROOT_DIR/{rtl_rel_path}"
FORMAL_FILE="properties.v"
CONFIG_FILE="{module_name}.sby"
TEMP_FILE="{module_name}_formal.v"

if [ ! -f "$ORIGINAL_FILE" ]; then
    echo "[SBY] ERROR: $ORIGINAL_FILE not found."
    exit 1
fi

awk -v f_file="$FORMAL_FILE" '/endmodule/{{system("cat " f_file); print; next}}1' "$ORIGINAL_FILE" > "$TEMP_FILE"

sby -f "$CONFIG_FILE"
STATUS=$?
rm -f "$TEMP_FILE"
exit $STATUS
"""


def main():
    parser = argparse.ArgumentParser(description="Create simulation and formal templates for a module")
    parser.add_argument("module", help="Module name (e.g. wb_arbiter_7to1)")
    parser.add_argument("rtl_path", help="Relative path to RTL file from repo root (e.g. rtl/bus/wb_arbiter_7to1.v)")
    args = parser.parse_args()

    repo_root = os.path.abspath(os.path.join(os.path.dirname(__file__), ".."))
    mod = args.module.strip()
    macro = mod.upper()

    sim_dir = os.path.join(repo_root, "test_rtl", "simulation", "icarus", mod)
    frm_dir = os.path.join(repo_root, "test_rtl", "formal", mod)

    os.makedirs(sim_dir, exist_ok=True)
    os.makedirs(frm_dir, exist_ok=True)

    files = {
        os.path.join(sim_dir, "run.sh"): SIM_RUN_SH.format(rtl_rel_path=args.rtl_path),
        os.path.join(sim_dir, "testbench.v"): SIM_TB_V.format(module_name=mod),
        os.path.join(frm_dir, f"{mod}.sby"): FORMAL_SBY.format(module_name=mod, macro_name=macro),
        os.path.join(frm_dir, "properties.v"): FORMAL_PROPERTIES_V.format(module_name=mod, macro_name=macro),
        os.path.join(frm_dir, "run.sh"): FORMAL_RUN_SH.format(module_name=mod, rtl_rel_path=args.rtl_path),
    }

    for path, content in files.items():
        if os.path.exists(path):
            print(f"Skipping existing: {path}")
            continue
        with open(path, "w", encoding="utf-8") as f:
            f.write(content)
        if path.endswith(".sh"):
            os.chmod(path, 0o755)
        print(f"Created: {path}")


if __name__ == "__main__":
    main()
