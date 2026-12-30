@echo off
setlocal
chcp 65001 >nul
set "PYTHONUTF8=1"
set "PYTHONDONTWRITEBYTECODE=1"
pushd "%~dp0"
if "%~1"=="" (
  echo 请在录稿页保存定稿，把 JSON 文件拖放到 publish.cmd 上。
  start "" "compose.html"
  goto end
)
set "BASE=py -3"
%BASE% -c "import sys;sys.exit(sys.version_info[:2] < (3,10))" >nul 2>&1
if errorlevel 1 set "BASE=python"
%BASE% -c "import sys;sys.exit(sys.version_info[:2] < (3,10))" >nul 2>&1
if errorlevel 1 (
  echo 出刊需要 Python 3.10 或更新版本。请按 GUIDE.md 安装，安装后重新拖入定稿。
  goto end
)
set "ENVROOT=%LOCALAPPDATA%\MistSmoke\py"
set "EXE=%ENVROOT%\Scripts\python.exe"
if not exist "%EXE%" (
  echo 正在为本地排版建立独立环境。
  %BASE% -m venv "%ENVROOT%"
  if errorlevel 1 goto failed
)
"%EXE%" -c "import typst,sys;sys.exit(typst.__version__!='0.15.2')" >nul 2>&1
if errorlevel 1 (
  echo 首次使用须联网安装排版工具 typst 0.15.2。不会发送稿件。
  "%EXE%" -m pip install --disable-pip-version-check -r requirements.txt
  if errorlevel 1 goto failed
)
if /I "%~2"=="--proof" (
  "%EXE%" publish.py --proof "%~f1"
) else (
  "%EXE%" publish.py "%~f1"
)
if errorlevel 1 goto failed
goto end
:failed
echo 请检查上面的提示，详情见 GUIDE.md。
:end
popd
pause
endlocal
