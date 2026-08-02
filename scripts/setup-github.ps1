param(
  [string]$RepoUrl = "https://github.com/PaulESantos/iucnr.git",
  [string]$Branch = "main",
  [switch]$Push
)

$ErrorActionPreference = "Stop"

function Step($Message) {
  Write-Host "==> $Message"
}

function Require-Command($Name) {
  if (-not (Get-Command $Name -ErrorAction SilentlyContinue)) {
    throw "No se encontro '$Name' en PATH. Instala o habilita $Name antes de continuar."
  }
}

Require-Command git
Require-Command gh

$repoRoot = git rev-parse --show-toplevel 2>$null
if (-not $repoRoot) {
  throw "Este directorio no parece ser un repositorio Git."
}

Set-Location $repoRoot

Step "Verificando autenticacion de GitHub"
gh auth status --hostname github.com
gh config set git_protocol https --host github.com

Step "Configurando remoto origin"
$originUrl = git remote get-url origin 2>$null
if ($LASTEXITCODE -ne 0) {
  git remote add origin $RepoUrl
} elseif ($originUrl -ne $RepoUrl) {
  git remote set-url origin $RepoUrl
}

$remotes = git remote
if ($remotes -contains "main") {
  Step "Eliminando remoto SSH duplicado 'main'"
  git remote remove main
}

Step "Verificando acceso al repositorio remoto"
git ls-remote origin | Out-Null

$currentBranch = git branch --show-current
if (-not $currentBranch) {
  throw "No estas en una rama local. Cambia a '$Branch' antes de continuar."
}

if ($currentBranch -ne $Branch) {
  Step "Renombrando rama '$currentBranch' a '$Branch'"
  git branch -M $Branch
}

if ($Push) {
  Step "Publicando '$Branch' en origin y configurando upstream"
  git push -u origin $Branch
} else {
  Step "Configuracion lista. Para publicar ejecuta:"
  Write-Host "    .\scripts\setup-github.ps1 -Push"
}

Step "Estado final"
git remote -v
git branch -vv
