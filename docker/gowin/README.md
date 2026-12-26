# Gowin EDA (Linux x86_64) Docker Runner

Use this container to run `gw_sh` (synthesis, P&R, and `.fs` bitstream generation for `GW5AT-LV60PG484A`) on an Intel (`x86_64`) Mac.

## Setup
1. Download the **Linux (`x86_64`)** Gowin EDA archive (`>= v1.9.10.03` Commercial or `>= v1.9.11.03` Education) from:
   https://www.gowinsemi.com/en/support/download_eda/
2. Place the `.tar.gz` file inside `docker/gowin/` (gitignored).
3. Start Docker Desktop:
   ```bash
   open -a Docker
   ```
4. Build the image:
   ```bash
   ./docker/gowin/build_image.sh
   ```
5. Run synthesis + P&R + `.fs` bitstream generation from the repo root:
   ```bash
   ./synthesize.sh --docker
   ```
