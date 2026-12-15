@echo on

:: Find proj, geos and sqlite3 from the host environment via pkg-config, see
:: patches\0001-link-proj-geos-and-sqlite-from-the-build-environment.patch.
set "PKG_CONFIG_PATH=%LIBRARY_LIB%\pkgconfig"

:: proj's proj.pc on Windows links `-lproj_9`, but the import library it ships
:: is proj.lib (only the DLL is proj_9.dll). Put a corrected copy in front.
mkdir "%SRC_DIR%\pkgconfig-override"
if errorlevel 1 exit 1
%PYTHON% -c "import pathlib, sys; src = pathlib.Path(sys.argv[1]); dst = pathlib.Path(sys.argv[2]); dst.write_text(src.read_text().replace('-lproj_9', '-lproj'))" "%LIBRARY_LIB%\pkgconfig\proj.pc" "%SRC_DIR%\pkgconfig-override\proj.pc"
if errorlevel 1 exit 1
set "PKG_CONFIG_PATH=%SRC_DIR%\pkgconfig-override;%PKG_CONFIG_PATH%"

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
