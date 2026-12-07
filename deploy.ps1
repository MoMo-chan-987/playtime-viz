param(
    [Parameter(Mandatory = $true)]
    [string]$RepoUrl
)

# 一条命令把 index.html 推到 GitHub，并给出 Pages / htmlpreview 两种链接
$ErrorActionPreference = "Stop"
Set-Location $PSScriptRoot

if (-not (Test-Path ".git")) {
    git init | Out-Null
    git branch -M main
}

git add -A
$dirty = git status --porcelain
if ($dirty) {
    git commit -m "publish: 游戏时长数据手札（单文件版）" | Out-Null
    Write-Host "[git] 已提交改动"
} else {
    Write-Host "[git] 没有新改动，直接用现有提交"
}

$existing = git remote 2>$null
if ($existing -contains "origin") { git remote remove origin }
git remote add origin $RepoUrl
git push -u origin main

if ($RepoUrl -match 'github\.com[:/](?<owner>[^/]+)/(?<repo>[^/.]+)') {
    $owner = $Matches['owner']
    $repo = $Matches['repo']
    Write-Host ""
    Write-Host "推送完成，接下来去仓库 Settings -> Pages："
    Write-Host "  Source = Deploy from a branch，Branch = main，目录 = /(root)，然后 Save"
    Write-Host ""
    Write-Host "启用后（首次约 1 分钟）："
    Write-Host "  https://$($owner.ToLower()).github.io/$repo/"
    Write-Host ""
    Write-Host "不想开 Pages 的话，这个链接也能直接渲染（走 htmlpreview）："
    Write-Host "  https://htmlpreview.github.io/?https://raw.githubusercontent.com/$owner/$repo/main/index.html"
}
