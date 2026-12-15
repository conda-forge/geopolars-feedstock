#!/usr/bin/env bash

set -euxo pipefail

# Find proj, geos and sqlite3 from the host environment via pkg-config, see
# patches/0001-link-proj-geos-and-sqlite-from-the-build-environment.patch.
export PKG_CONFIG_PATH="${PREFIX}/lib/pkgconfig"

# Upstream fills in the shared `@doc` docstrings in the sources before
# building wheels (`make wheel`), so do the same.
"${PYTHON}" scripts/expand_docstrings.py geopolars/geopolars

cargo-bundle-licenses --format yaml --output "${SRC_DIR}/THIRDPARTY.yml"

cd geopolars
maturin build --release --locked --jobs "${CPU_COUNT}" --out dist
"${PYTHON}" -m pip install dist/geopolars-*.whl --no-deps --no-build-isolation -vv
