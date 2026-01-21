# FORZAR CODIFICACION UTF-8 EN LA CONSOLA (Para caracteres especiales y colores)
$OutputEncoding = [System.Text.Encoding]::UTF8
[Console]::OutputEncoding = [System.Text.Encoding]::UTF8

# GESTOR DE PROYECTOS C para VS Code (Creacion, Borrado, Anadir Archivo y Configuracion automatica)
# --------------------------------------------------------------------------
# --- CONFIGURACION DE TU COMPILADOR (MinGW/GCC) ---
$MinGWDir = "C:/mingw64"
$BinPath = "$MinGWDir/bin"
$GCCVersion = "15.2.0"
$CompilerPath = "$BinPath/gcc.exe"

# --------------------------------------------------------------------------
# --- FUNCION 1: CREAR PROYECTO (Carpeta y archivos de configuracion) ---
# --------------------------------------------------------------------------
function New-CProject {
    Write-Host "---------------------------------------------------------"
    $ProjectName = Read-Host -Prompt "Introduce el nombre del NUEVO proyecto (Ej: Tarea1)"

    $ProjectDir = Join-Path (Get-Location) $ProjectName
    if (Test-Path $ProjectDir) {
        Write-Host "Error: La carpeta '$ProjectName' ya existe. Intenta con otro nombre." -ForegroundColor Red
        return
    }
    New-Item -ItemType Directory -Path $ProjectDir | Out-Null
    Set-Location $ProjectDir
    New-Item -ItemType Directory -Path ".vscode" | Out-Null

    # ---- VSCode Configs ----
    $CppPropertiesJson = @"
{
    "configurations": [
        {
            "name": "Win32",
            "includePath": [
                "\${workspaceFolder}/**",
                "$MinGWDir/include",
                "$BinPath/../lib/gcc/x86_64-w64-mingw32/$GCCVersion/include"
            ],
            "defines": ["_DEBUG", "UNICODE", "_UNICODE"],
            "compilerPath": "$CompilerPath",
            "cStandard": "c17",
            "cppStandard": "c++17",
            "intelliSenseMode": "windows-gcc-x64"
        }
    ],
    "version": 4
}
"@
    $CppPropertiesJson | Out-File -FilePath ".vscode\c_cpp_properties.json" -Encoding UTF8

    $TasksJson = @"
{
    "version": "2.0.0",
    "tasks": [
        {
            "label": "build",
            "type": "shell",
            "command": "$CompilerPath",
            "args": [
                "-g",
                "main.c",
                "-o",
                "\${workspaceFolder}/${ProjectName}.exe"
            ],
            "group": { "kind": "build", "isDefault": true },
            "presentation": { "reveal": "always" },
            "problemMatcher": ["\$gcc"]
        }
    ]
}
"@
    $TasksJson | Out-File -FilePath ".vscode\tasks.json" -Encoding UTF8

    $LaunchJson = @"
{
    "version": "0.2.0",
    "configurations": [
        {
            "name": "(gdb) Launch",
            "type": "cppdbg",
            "request": "launch",
            "program": "\${workspaceFolder}/${ProjectName}.exe",
            "args": [],
            "stopAtEntry": false,
            "cwd": "\${workspaceFolder}",
            "environment": [],
            "externalConsole": false,
            "MIMode": "gdb",
            "miDebuggerPath": "$BinPath/gdb.exe",
            "setupCommands": [
                { "description": "Enable pretty-printing for gdb", "text": "-enable-pretty-printing", "ignoreFailures": true }
            ],
            "preLaunchTask": "build"
        }
    ]
}
"@
    $LaunchJson | Out-File -FilePath ".vscode\launch.json" -Encoding UTF8

    # ---- Archivos del proyecto ----
    $MainC = @"
#include <stdio.h>

int main() {
    printf("Hola, mundo! Esto es el proyecto ${ProjectName}.\n");
    return 0;
}
"@
    $MainC | Out-File -FilePath "main.c" -Encoding UTF8

    # ---- unir_codigos.py ----
    $UnirCodigosPy = @"
import os

def main():
    folder = os.path.dirname(os.path.abspath(__file__))
    archivos_c = [f for f in os.listdir(folder) if f.lower().endswith(".c")]
    archivos_c.sort()

    if not archivos_c:
        print("No se encontraron archivos .c en esta carpeta.")
        input("Presiona Enter para salir...")
        return

    salida = os.path.join(folder, "codigo_unido.txt")

    with open(salida, "w", encoding="utf-8") as out:
        for nombre in archivos_c:
            ruta = os.path.join(folder, nombre)
            out.write(f"===== {nombre} =====\\n\\n")
            with open(ruta, "r", encoding="utf-8", errors="replace") as f:
                out.write(f.read())
            out.write("\\n\\n")

    print(f"Archivo creado: {salida}")
    input("Presiona Enter para salir...")

if __name__ == "__main__":
    main()
"@
    $UnirCodigosPy | Out-File -FilePath "unir_codigos.py" -Encoding UTF8

    Write-Host "OK: Proyecto C '$ProjectName' creado y configurado con exito." -ForegroundColor Green
    Write-Host "OK: Script 'unir_codigos.py' agregado dentro del proyecto." -ForegroundColor Cyan
    Start-Process code $ProjectDir
    exit
}

# --------------------------------------------------------------------------
# FUNCIONES 2, 3 y 4 (igual que antes, sin cambios)
# --------------------------------------------------------------------------
# [Copia aquí tus funciones Remove-CProject, New-CFile y Remove-CFile completas,
# ya que esas no causaban el error.]

# --------------------------------------------------------------------------
# --- MENU PRINCIPAL ---
# --------------------------------------------------------------------------
Write-Host "========================================================="
Write-Host "        --- GESTOR RAPIDO DE PROYECTOS C (VS CODE) ---"
Write-Host "========================================================="

while ($true) {
    Write-Host "`nSelecciona una opcion:`n" -ForegroundColor Yellow
    Write-Host "  1: Crear un NUEVO proyecto C (Carpeta + Configuracion)" -ForegroundColor Green
    Write-Host "  2: Borrar proyecto(s) C existente(s)" -ForegroundColor Red
    Write-Host "  3: Anadir un NUEVO archivo (.c o .h) a un proyecto existente" -ForegroundColor DarkYellow
    Write-Host "  4: Borrar un archivo (.c o .h) DENTRO de un proyecto existente" -ForegroundColor Magenta
    Write-Host "  5: Salir" -ForegroundColor Cyan

    $Choice = Read-Host -Prompt "Opcion (1/2/3/4/5)"
    switch ($Choice) {
        "1" { New-CProject }
        "2" { Remove-CProject }
        "3" { New-CFile }
        "4" { Remove-CFile }
        "5" { Write-Host "Saliendo..." -ForegroundColor Cyan; exit }
        default { Write-Host "Opcion no valida. Intentalo de nuevo." -ForegroundColor Yellow }
    }
}
