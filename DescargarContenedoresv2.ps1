# Ruta donde se guardarán los archivos .tar
$User = "vulhub"
$OutputDir = "E:\LABS HACKING\$User"

# Crear carpeta si no existe
if (!(Test-Path -Path $OutputDir)) {
    New-Item -ItemType Directory -Path $OutputDir -Force | Out-Null
}

# Usuario de Docker Hub
$Page = 1
$PageSize = 100
$HasMore = $true

# Función para obtener el primer tag disponible
function Get-FirstDockerTag {
    param (
        [string]$Image
    )
    $TagUrl = "https://hub.docker.com/v2/repositories/$User/$Image/tags?page_size=1"
    try {
        $TagResp = Invoke-RestMethod -Uri $TagUrl
        return $TagResp.results[0].name
    } catch {
        return $null
    }
}

while ($HasMore) {
    # Consultar página actual
    $Url = "https://hub.docker.com/v2/repositories/$User/?page=$Page&page_size=$PageSize"
    Write-Host "`n🔄 Consultando página $Page..."
    $Response = Invoke-RestMethod -Uri $Url
    $Images = $Response.results | ForEach-Object { $_.name }

    if ($Images.Count -eq 0) {
        Write-Host "✅ No hay más imágenes en la página $Page."
        break
    }

    foreach ($Image in $Images) {
        # Obtener tag válido
        $Tag = Get-FirstDockerTag -Image $Image
        if (-not $Tag) {
            Write-Host "[!] No se encontró tag para $User/$Image" -ForegroundColor Yellow
            continue
        }

            $FullName = "${User}/${Image}:${Tag}"
            $SafeImageName = "${User}-${Image}-${Tag}" -replace '[^a-zA-Z0-9_.-]', '-'
            $TarPath = Join-Path -Path $OutputDir -ChildPath "$SafeImageName.tar"


        Write-Host "=====> Procesando: $FullName"

        if (Test-Path -Path $TarPath) {
            Write-Host "[✔] Ya existe: $TarPath — saltando." -ForegroundColor Green
            continue
        }

        # Descargar imagen
        Write-Host "[*] Descargando imagen..."
        docker pull $FullName

        if ($LASTEXITCODE -ne 0) {
            Write-Host "[!] Error al descargar $FullName" -ForegroundColor Red
            continue
        }

        # Guardar como .tar
        Write-Host "[*] Guardando imagen en $TarPath"
        docker save -o $TarPath $FullName

        if (!(Test-Path -Path $TarPath)) {
            Write-Host "[!] Error al guardar $FullName" -ForegroundColor Red
            continue
        }

        # Ejecutar contenedor brevemente (opcional)
        Write-Host "[*] Ejecutando contenedor por 10 segundos..."
        $ContainerID = docker run -d $FullName
        Start-Sleep -Seconds 10

        # Detener y eliminar contenedor
        Write-Host "[*] Deteniendo y eliminando contenedor..."
        docker stop $ContainerID | Out-Null
        docker rm $ContainerID | Out-Null

        # Eliminar imagen local
        Write-Host "[*] Eliminando imagen local..."
        docker rmi $FullName | Out-Null

        Write-Host "[✓] Completado: $FullName" -ForegroundColor Cyan
        Write-Host "-----------------------------"
    }

    if ($null -ne $Response.next) {
        $Page++
    } else {
        $HasMore = $false
        Write-Host "`n🏁 Todas las páginas procesadas."
    }
}

Write-Host "`n🎉 Todas las imágenes de $User fueron descargadas y guardadas en '$OutputDir'" -ForegroundColor Magenta
