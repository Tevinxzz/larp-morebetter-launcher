@echo off
rem Compila LARP-MoreBetter-Launcher.exe com o csc do .NET Framework 4 (vem com o Windows).
set CSC=%WINDIR%\Microsoft.NET\Framework64\v4.0.30319\csc.exe
cd /d "%~dp0launcher-morebetter\host"
"%CSC%" /nologo /target:winexe /platform:x64 /optimize /win32icon:icon.ico /out:..\..\LARP-MoreBetter-Launcher.exe /r:..\runtime\Microsoft.Web.WebView2.Core.dll /r:..\runtime\Microsoft.Web.WebView2.WinForms.dll /r:System.Windows.Forms.dll /r:System.Drawing.dll Host.cs
