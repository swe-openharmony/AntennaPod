@echo off
set "JAVA_HOME=C:\Users\15128\.jdks\openjdk-22.0.2"
set "DEVECO_SDK_HOME=D:\Program Files\DevEco Studio\sdk"
set "DEVECO_HOME=D:\Program Files\DevEco Studio"
set "NODE_HOME=D:\Program Files\DevEco Studio\tools\node"
set "PATH=%NODE_HOME%;%JAVA_HOME%\bin;%DEVECO_HOME%\tools\ohpm\bin;%DEVECO_HOME%\tools\hvigor\bin;%PATH%"
cd /d "D:\HomeTrans\spec_to_app\harmony\opus-4.7\AntennaPod"
"%NODE_HOME%\node.exe" "%DEVECO_HOME%\tools\hvigor\bin\hvigorw.js" assembleHap --mode module -p module=entry --no-daemon 2>&1
