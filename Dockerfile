# escape=`
FROM mcr.microsoft.com/windows/servercore:ltsc2022
COPY build.ps1 C:\build.ps1
RUN powershell -NoProfile -ExecutionPolicy Bypass -File C:\build.ps1
