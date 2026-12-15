@echo on

:: Find proj, geos and sqlite3 from the host environment via pkg-config, see
:: patches\0001-link-proj-geos-and-sqlite-from-the-build-environment.patch.
set "PKG_CONFIG_PATH=%LIBRARY_LIB%\pkgconfig"

:: Upstream fills in the shared `@doc` docstrings in the sources before
:: building wheels (`make wheel`), so do the same.
%PYTHON% scripts\expand_docstrings.py geopolars\geopolars
if errorlevel 1 exit 1

cargo-bundle-licenses --format yaml --output %SRC_DIR%\THIRDPARTY.yml
if errorlevel 1 exit 1

cd geopolars
if errorlevel 1 exit 1
maturin build --release --locked --jobs %CPU_COUNT% --out dist
if errorlevel 1 exit 1

for %%w in (dist\geopolars-*.whl) do (
    %PYTHON% -m pip install %%w --no-deps --no-build-isolation -vv
    if errorlevel 1 exit 1
)
