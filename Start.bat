@echo off

REM 检查是否传入了参数
if "%*"=="" (
  echo 请输入参数，例如: registerService.bat --ppp=123 --abc=456
)

echo 正在关闭旧的 RobotsServer.jar / RemoteClient.jar 进程...
powershell -NoProfile -ExecutionPolicy Bypass -Command "Get-CimInstance Win32_Process | Where-Object { $_.Name -match '^(javaw|java)\.exe$' -and ($_.CommandLine -like '*RobotsServer.jar*' -or $_.CommandLine -like '*RemoteClient.jar*') } | ForEach-Object { Stop-Process -Id $_.ProcessId -Force -ErrorAction SilentlyContinue }"

set args=%*

REM 获取可用端口
for /f "delims=" %%p in ('powershell -Command "$port=49152; while($port -le 65535) { $t = New-Object System.Net.Sockets.TcpListener([System.Net.IPAddress]::Any, $port); try { $t.Start(); $t.Stop(); Write-Host $port; break; } catch { $port++; } }"') do (
    set "available_port=%%p"
)

echo find avaliable_port: %available_port%

sc stop RemoteClientService

sc delete RemoteClientService

echo 创建服务: sc create RemoteClientService binPath= "\"%~dp0RemoteClientService.exe\" --exepath=\"%~dp0RobotsServerStart.bat\" --robotPort=%available_port% %args%" start= auto

sc create RemoteClientService binPath= "\"%~dp0RemoteClientService.exe\" --exepath=\"%~dp0RobotsServerStart.bat\" --robotPort=%available_port% %args%" start= auto

sc start RemoteClientService

sc stop RemoteClientExe

sc delete RemoteClientExe

echo 创建服务: sc create RemoteClientExe binPath= "\"%~dp0RemoteClient.exe\"

sc create RemoteClientExe binPath= "\"%~dp0RemoteClient.exe\" --javaPath=\"javaw.exe\" --jarPath=\"%~dp0RemoteClient.jar\" --configFile=\"%~dp0Config.properties\" --robotPort=%available_port% %args%"  start= auto

sc start RemoteClientExe

