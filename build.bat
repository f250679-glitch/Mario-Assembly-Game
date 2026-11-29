@echo off
nasm mario.asm -f bin -o MARIO.COM
if errorlevel 1 goto err
echo Build successful: MARIO.COM
goto end
:err
echo Build failed!
:end
