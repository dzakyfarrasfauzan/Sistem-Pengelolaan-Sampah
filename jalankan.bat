@echo off
REM Menjalankan backend dan frontend Sistem Pengelolaan Sampah
cd /d "%~dp0"

REM Hentikan aplikasi lama yang masih berjalan di port 3000 (backend) dan 5173/5174 (frontend)
echo Menghentikan aplikasi lama bila masih berjalan...
for %%P in (3000 5173 5174) do (
  for /f "tokens=5" %%I in ('netstat -ano ^| findstr /R /C:":%%P .*LISTENING"') do taskkill /F /PID %%I >nul 2>&1
)
timeout /t 2 /nobreak >nul

REM npm install memasang library yang belum ada (mis. socket.io); bila sudah lengkap prosesnya cepat
start "Backend - Sistem Pengelolaan Sampah" cmd /k "npm install --no-audit --no-fund && npm start"
start "Frontend - Sistem Pengelolaan Sampah" cmd /k "cd frontend && npm install --no-audit --no-fund && npm run dev -- --port 5173 --strictPort"
timeout /t 20 /nobreak >nul
start "" http://localhost:5173
