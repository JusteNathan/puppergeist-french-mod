@echo off
rem Lanceur Windows de la traduction francaise de Puppergeist.
rem Double-clic : menu interactif. Arguments : install | uninstall | status [--path DOSSIER_JEU]
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0Traduction-Francaise.ps1" %*
if errorlevel 1 pause
