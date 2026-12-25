# Hermes portable para Windows (x64)

Proyecto no oficial. Sin probar todavia: revisa el primer build.

## Compilar con GitHub Actions (recomendado)
1. Crea un repositorio y sube estos archivos (incluida la carpeta .github).
2. Actions > Hermes portable > Run workflow.
3. Descarga el ZIP desde Releases.

## Compilar con Docker
Necesita Windows Pro/Enterprise y Docker Desktop en modo "Windows containers".

    docker build -t hermes-portable .
    docker create --name hp hermes-portable
    docker cp hp:C:\out\Hermes-portable-win-x64.zip .
    docker rm hp

## Usar (sin internet)
1. Extrae el ZIP en C:\ para que quede C:\HermesPortable (la ruta no se puede cambiar).
2. Revisa la IP en C:\HermesPortable\home\config.yaml.
3. Ejecuta C:\HermesPortable\hermes.bat
