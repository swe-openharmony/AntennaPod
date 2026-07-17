@echo off
set "JAVA_HOME=C:\Users\15128\.jdks\openjdk-22.0.2"
set "DEVECO_HOME=D:\Program Files\DevEco Studio"
set "NODE_HOME=D:\Program Files\DevEco Studio\tools\node"
set "PATH=%NODE_HOME%;%JAVA_HOME%\bin;%DEVECO_HOME%\tools\ohpm\bin;%PATH%"
cd /d "D:\HomeTrans\spec_to_app\harmony\opus-4.7\AntennaPod"
call "%DEVECO_HOME%\tools\ohpm\bin\ohpm.bat" install 2>&1
