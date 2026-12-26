#!/bin/bash
set -e
if [ -f "$HOME/oss-cad-suite/environment" ]; then
    source "$HOME/oss-cad-suite/environment"
fi

ROOT_DIR="$(cd "../../../.." && pwd)"
RTL_INC="-I$ROOT_DIR/rtl/soc"
RTL_SRCS="$ROOT_DIR/rtl/bus/wb_arbiter_7to1.v \
          $ROOT_DIR/rtl/bus/wb_decoder.v \
          $ROOT_DIR/rtl/bus/wb_interconnect.v \
          $ROOT_DIR/rtl/periph/bus_health_latch.v \
          $ROOT_DIR/rtl/soc/top.v"

iverilog -g2012 -Wall $RTL_INC -o testbench testbench.v $RTL_SRCS
vvp testbench
