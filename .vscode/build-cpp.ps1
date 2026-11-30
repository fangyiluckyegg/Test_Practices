<#
.SYNOPSIS
    Compile one C++ source file with the locally installed MSVC toolchain.

.DESCRIPTION
    The workspace is opened in VS Code at D:\WorkSpace\Test_Practices.  This
    script is invoked by tasks.json with the active editor file as its only
    argument.  It manually establishes the MSVC INCLUDE / LIB / PATH
    environment (vcvars64.bat cannot be used here because it calls reg.exe,
    which is blocked by the local security policy) and then calls cl.exe.

    Every build artifact (exe, obj, compiler PDB, linker PDB, ILK, IDB) is
    created inside D:\WorkSpace\Test_Practices\build.  No artifact is ever
    written next to the source file, and the source file itself is never
    modified.

    The source path is passed to cl.exe in its original Unicode form.  Only
    when cl.exe rejects that path (MSVC C1083) does the script fall back to a
    temporary ASCII-named copy with a leading #line directive that maps debug
    information back to the original source path, so that cppvsdbg
    breakpoints still bind to the file shown in the editor.
#>

[CmdletBinding()]
param(
    [Parameter(Mandatory = $true, Position = 0)]
    [ValidateNotNullOrEmpty()]
    [string] $SourceFile
)

$ErrorActionPreference = 'Stop'

# ---------------------------------------------------------------------------
# Verified local toolchain locations.
# ---------------------------------------------------------------------------
$msvcRoot   = 'C:\Program Files (x86)\Microsoft Visual Studio\18\BuildTools\VC\Tools\MSVC\14.52.37025'
$sdkRoot    = 'C:\Program Files (x86)\Windows Kits\10'
$sdkVersion = '10.0.26100.0'
$clExe      = Join-Path $msvcRoot 'bin\Hostx64\x64\cl.exe'

foreach ($required in @($msvcRoot, $clExe, (Join-Path $sdkRoot "Include\$sdkVersion\ucrt"))) {
    if (-not (Test-Path -LiteralPath $required)) {
        throw "MSVC/SDK 路径不存在，无法编译：$required"
    }
}

# ---------------------------------------------------------------------------
# Resolve the source file without letting wildcards ([ ]) in its name expand.
# ---------------------------------------------------------------------------
if (-not (Test-Path -LiteralPath $SourceFile -PathType Leaf)) {
    throw "源文件不存在：$SourceFile"
}
$sourcePath = (Resolve-Path -LiteralPath $SourceFile).ProviderPath
$extension  = [System.IO.Path]::GetExtension($sourcePath)
if ($extension -notin @('.cpp', '.cc', '.cxx')) {
    throw "仅支持编译 C++ 源文件（.cpp/.cc/.cxx），当前文件：$sourcePath"
}
$baseName = [System.IO.Path]::GetFileNameWithoutExtension($sourcePath)

# ---------------------------------------------------------------------------
# The build directory is the workspace-level "build" folder, never the
# folder that happens to contain the active source file.
# ---------------------------------------------------------------------------
$workspaceRoot = Split-Path -Parent $PSScriptRoot
$buildDir      = Join-Path $workspaceRoot 'build'
if (-not (Test-Path -LiteralPath $buildDir -PathType Container)) {
    New-Item -ItemType Directory -Path $buildDir -Force | Out-Null
}

# Remove stale outputs for this source name so a failed build cannot leave a
# previously built executable that looks current.
foreach ($suffix in @('.exe', '.obj', '.pdb', '.compiler.pdb', '.ilk', '.idb', '.exp', '.lib')) {
    $stale = Join-Path $buildDir ($baseName + $suffix)
    if (Test-Path -LiteralPath $stale) {
        Remove-Item -LiteralPath $stale -Force -ErrorAction SilentlyContinue
    }
}

# ---------------------------------------------------------------------------
# Manually reproduce the parts of vcvars64.bat that cl.exe and link.exe need.
# ---------------------------------------------------------------------------
$includeDirs = @(
    (Join-Path $msvcRoot 'include'),
    (Join-Path $sdkRoot "Include\$sdkVersion\ucrt"),
    (Join-Path $sdkRoot "Include\$sdkVersion\shared"),
    (Join-Path $sdkRoot "Include\$sdkVersion\um"),
    (Join-Path $sdkRoot "Include\$sdkVersion\winrt")
)
$libDirs = @(
    (Join-Path $msvcRoot 'lib\x64'),
    (Join-Path $sdkRoot "Lib\$sdkVersion\ucrt\x64"),
    (Join-Path $sdkRoot "Lib\$sdkVersion\um\x64")
)

$env:INCLUDE = ($includeDirs -join ';')
$env:LIB     = ($libDirs -join ';')
$env:PATH    = (Join-Path $msvcRoot 'bin\Hostx64\x64') + ';' + $env:PATH

# ---------------------------------------------------------------------------
# Helper: run cl.exe from inside the build directory.  Using relative output
# names keeps every artifact in build/ and avoids quoting an absolute output
# path that may contain spaces or Unicode characters.
# ---------------------------------------------------------------------------
function Invoke-ClCompile {
    param(
        [Parameter(Mandatory = $true)][string] $Executable,
        [Parameter(Mandatory = $true)][string[]] $Arguments,
        [Parameter(Mandatory = $true)][string] $WorkingDirectory
    )

    $previousPreference = $ErrorActionPreference
    $ErrorActionPreference = 'Continue'
    Push-Location -LiteralPath $WorkingDirectory
    try {
        $nativeOutput = & $Executable @Arguments 2>&1
        $nativeExitCode = [int] $LASTEXITCODE
    }
    finally {
        Pop-Location
        $ErrorActionPreference = $previousPreference
    }

    return [pscustomobject]@{
        ExitCode = $nativeExitCode
        Output   = (($nativeOutput | ForEach-Object { [string] $_ }) -join [Environment]::NewLine)
    }
}

$compilerPdb = $baseName + '.compiler.pdb'
$linkerPdb   = $baseName + '.pdb'

$clArguments = @(
    '/nologo',
    '/Zi',
    '/EHsc',
    '/std:c++17',
    '/utf-8',
    '/W3',
    '/Od',
    ('/Fo' + $baseName + '.obj'),
    ('/Fe' + $baseName + '.exe'),
    ('/Fd' + $compilerPdb),
    $sourcePath,
    '/link',
    ('/PDB:' + $linkerPdb)
)

$result = Invoke-ClCompile -Executable $clExe -Arguments $clArguments -WorkingDirectory $buildDir
if ($result.Output.Trim().Length -gt 0) {
    Write-Output $result.Output
}

# ---------------------------------------------------------------------------
# Fallback: some cl.exe builds cannot resolve a source path that contains
# non-ASCII characters.  Recompile an ASCII-named copy whose first line maps
# all subsequent lines back to the real source, preserving breakpoint binding.
# ---------------------------------------------------------------------------
$tempSourcePath = $null
if ($result.ExitCode -ne 0 -and $result.Output -match 'C1083|cannot open source file|无法打开源文件') {
    $tempSourcePath = Join-Path $buildDir ('._vscode_tmp_' + [guid]::NewGuid().ToString('N') + '.cpp')
    $originalText = [System.IO.File]::ReadAllText($sourcePath, [System.Text.Encoding]::UTF8)
    $mappedPath = $sourcePath.Replace('\', '/')
    $lineDirective = '#line 1 "' + $mappedPath + '"' + [Environment]::NewLine
    $utf8NoBom = New-Object System.Text.UTF8Encoding($false)
    [System.IO.File]::WriteAllText($tempSourcePath, $lineDirective + $originalText, $utf8NoBom)

    $fallbackArguments = @(
        '/nologo',
        '/Zi',
        '/EHsc',
        '/std:c++17',
        '/utf-8',
        '/W3',
        '/Od',
        ('/Fo' + $baseName + '.obj'),
        ('/Fe' + $baseName + '.exe'),
        ('/Fd' + $compilerPdb),
        $tempSourcePath,
        '/link',
        ('/PDB:' + $linkerPdb)
    )

    Write-Output '检测到 cl.exe 无法直接解析原始 Unicode 源路径，启用 #line 源文件映射回退方案。'
    $result = Invoke-ClCompile -Executable $clExe -Arguments $fallbackArguments -WorkingDirectory $buildDir
    if ($result.Output.Trim().Length -gt 0) {
        Write-Output $result.Output
    }
}

if ($null -ne $tempSourcePath -and (Test-Path -LiteralPath $tempSourcePath)) {
    Remove-Item -LiteralPath $tempSourcePath -Force -ErrorAction SilentlyContinue
}

$exePath = Join-Path $buildDir ($baseName + '.exe')
$pdbPath = Join-Path $buildDir $linkerPdb
$objPath = Join-Path $buildDir ($baseName + '.obj')

if ($result.ExitCode -ne 0) {
    throw "编译失败（cl.exe 退出码 $($result.ExitCode)）：$sourcePath"
}
foreach ($artifact in @($exePath, $objPath, $pdbPath)) {
    if (-not (Test-Path -LiteralPath $artifact -PathType Leaf)) {
        throw "编译未生成预期产物：$artifact"
    }
}

Write-Output ("编译成功: {0}" -f $sourcePath)
Write-Output ("EXE : {0}" -f $exePath)
Write-Output ("OBJ : {0}" -f $objPath)
Write-Output ("PDB : {0}" -f $pdbPath)
