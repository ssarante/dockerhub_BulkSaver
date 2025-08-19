# 🔥 Downloader de Imágenes Docker

Este script en **PowerShell** permite descargar automáticamente todas las imágenes de un usuario en **Docker Hub** (en este caso `vulhub`), exportarlas a formato `.tar` y almacenarlas en un directorio local para usarlas en entornos de **laboratorios de hacking, pentesting o entornos offline**.

---

## ⚡ Características
- Descarga todas las imágenes de un usuario de Docker Hub (por defecto `vulhub`).
- Guarda cada imagen en formato `.tar` dentro de la carpeta configurada.
- Evita descargar imágenes duplicadas (si ya existen en el directorio).
- Ejecuta brevemente cada contenedor para verificar que funciona.
- Limpia las imágenes locales después de exportarlas para ahorrar espacio.
- Soporta paginación automática (descarga todo el repositorio del usuario).

---

## 📂 Estructura de salida
Cada imagen se guarda con el formato:


---

## 🛠️ Requisitos
- Windows con **PowerShell 5+** o **PowerShell Core**.
- Docker instalado y en el `PATH`.
- Acceso a internet para consultar la API de Docker Hub.

---

## 🚀 Uso

1. Clona este repositorio o copia el script.
2. Edita la variable de salida (`$OutputDir`) en el script:
   ```powershell
   $User = "vulhub"
   $OutputDir = "E:\LABS HACKING\$User"
