# Live Local Translator: one-line tester install (D-61, T-307).
#
# Published as https://llt-docs.vercel.app/install.ps1 and run as:
#   powershell -ExecutionPolicy Bypass -c "irm https://llt-docs.vercel.app/install.ps1 | iex"
# The same file is the source in this repository (scripts/install/install.ps1) and the copy in LLT-Docs static/.
#
# What it does, in order:
#   1. Check the PC: x64 Windows (not ARM64), curl.exe, not SYSTEM.
#   2. Read latest.json and check it (schema, fields, https URLs, names without a path).
#   3. Look for an installed copy of the app identity: a development registration stops the script; the same
#      package says so and ends; a newer installed release stops; an older one is an update; the other package
#      of the same release is a switch.
#   4. Check free space on the system drive against the package's freeBytes.
#   5. Say what will happen and ask Y/N. LLT_YES=1 skips the question.
#   6. Download the package and the frameworks with curl.exe into %LOCALAPPDATA%\LiveLocalTranslator-setup\<label>.
#   7. Check size and SHA-256, then rename.
#   8. Check the signers (the package certificate thumbprint; the frameworks are Microsoft-signed).
#   9. Add the test certificate to LocalMachine\TrustedPeople with one elevated PowerShell, if it is not there yet.
#  10. Add-AppxPackage -DependencyPath as the normal user. -ForceUpdateFromAnyVersion only for a switch of package.
#  11. Check with Get-AppxPackage, delete the setup files this script made, and say how to start and uninstall.
#
# Rules that shaped the code:
#   - Save as ASCII with no BOM. irm can pass a BOM or wrong characters to iex.
#   - Under iex, exit closes the user's window; the work is in Invoke-LltInstall, called on the last line. Stop
#     with return or throw. $PSScriptRoot is empty under iex, so options come from environment variables:
#       LLT_INSTALL_MANIFEST  another manifest URL (http is allowed only for 127.0.0.1, for tests)
#       LLT_INSTALL_DRYRUN=1  stops before step 9 (the certificate step)
#       LLT_VARIANT=cpu|cuda  force the package instead of the suggestion
#       LLT_YES=1             skip the Y/N question
#       LLT_RETRY_WAIT_SCALE  test hook: multiplies the retry waits (0 = no sleep); default 1
#   - The certificate constants are the PUBLIC certificate only (subject CN=LENOVO, thumbprint below), taken from
#     the signer of the existing 1.0.0.1 test package. No private key, no store write here.
#   - The parts take their inputs as parameters (OS info, GPU info, installed package, manifest text, today), so the
#     tests can call them without installing anything.

function Get-LltOsInfo {
    $arch = [string]$env:PROCESSOR_ARCHITECTURE
    $archWow = [string]$env:PROCESSOR_ARCHITEW6432
    $isArm = ($arch -eq 'ARM64') -or ($archWow -eq 'ARM64')
    return @{
        WindowsBuild = [int][Environment]::OSVersion.Version.Build
        Is64Bit = [bool][Environment]::Is64BitOperatingSystem
        IsArm64 = $isArm
        HasCurl = [bool](Get-Command 'curl.exe' -ErrorAction SilentlyContinue)
        IsSystem = ([Security.Principal.WindowsIdentity]::GetCurrent().User.Value -eq 'S-1-5-18')
    }
}

function Test-LltOsInfo {
    param($OsInfo)
    if (-not $OsInfo.Is64Bit) { throw 'This installer needs 64-bit Windows.' }
    if ($OsInfo.IsArm64) { throw 'This installer supports x64 Windows only. ARM64 Windows is not supported.' }
    if (-not $OsInfo.HasCurl) { throw 'curl.exe was not found. Windows 11 includes it; install the curl command-line tool and run the command again.' }
    if ($OsInfo.IsSystem) { throw 'Do not run this installer as the SYSTEM account. Run it as your normal user.' }
}

function Test-LltManifestUrl {
    param([string]$Url)
    $u = $null
    if (-not [Uri]::TryCreate($Url, [UriKind]::Absolute, [ref] $u)) { throw "The manifest address is not a URL: $Url" }
    if ($u.Scheme -eq 'https') { return }
    if ($u.Scheme -eq 'http' -and $u.Host -eq '127.0.0.1') { return }
    throw "The manifest address must use https (http is allowed only for 127.0.0.1 in tests): $Url"
}

function Test-LltHttpsUrl {
    param([string]$Url, [bool]$AllowLocalHttp = $false, [string]$What = 'file')
    # https always. Plain http is accepted only for a manifest that itself came from 127.0.0.1 (the tests), so an
    # https latest.json cannot point the installer at http://127.0.0.1.
    $u = $null
    if (-not [Uri]::TryCreate($Url, [UriKind]::Absolute, [ref] $u)) { throw "The ${What} URL is not a URL: $Url" }
    if ($u.Scheme -eq 'https') { return }
    if ($AllowLocalHttp -and $u.Scheme -eq 'http' -and $u.Host -eq '127.0.0.1') { return }
    throw "The ${What} URL must use https (http is allowed only for 127.0.0.1 in tests): $Url"
}

function Test-LltFileName {
    param([string]$Name, [string]$What)
    if (-not $Name) { throw "The manifest has an empty $What name." }
    if ($Name -eq '.' -or $Name -eq '..' -or $Name.Contains('..')) { throw "The $What name has a path in it: $Name" }
    if ($Name -match '[\\/:*?"<>|]') { throw "The $What name has a path or a reserved character in it: $Name" }
}

function Test-LltSha256 {
    param([string]$Hash, [string]$What)
    if (-not $Hash -or $Hash -notmatch '^[0-9a-fA-F]{64}$') { throw "The manifest has a bad SHA-256 for ${What}: $Hash" }
}

# Parses and checks latest.json text. Returns the manifest object (PSCustomObject). Throws on any problem.
function Test-LltManifest {
    param([string]$JsonText, [bool]$AllowLocalHttp = $false)
    if (-not $JsonText) { throw 'The manifest is empty.' }
    try { $m = $JsonText | ConvertFrom-Json } catch { throw "latest.json is not valid JSON: $($_.Exception.Message)" }
    if ($null -eq $m) { throw 'latest.json is empty.' }
    if ("$($m.schema)" -ne '1') { throw "Unsupported latest.json schema '$($m.schema)' (this installer reads schema 1)." }
    if (-not $m.release -or ("$($m.release)" -notmatch '^\d+\.\d+\.\d+$')) { throw "latest.json has a missing or bad release: '$($m.release)'" }
    if ($null -eq $m.minBuild -or ("$($m.minBuild)" -notmatch '^\d+$')) { throw 'latest.json has a missing or bad minBuild.' }
    if ($m.PSObject.Properties.Name -contains 'testBuildEnds' -and $null -ne $m.testBuildEnds -and "$($m.testBuildEnds)" -ne '') {
        $ends = [datetime]::MinValue
        $fmt = [Globalization.CultureInfo]::InvariantCulture
        if (-not [datetime]::TryParseExact([string]$m.testBuildEnds, 'yyyy-MM-dd', $fmt, [Globalization.DateTimeStyles]::None, [ref] $ends)) {
            throw "latest.json has a bad testBuildEnds date: '$($m.testBuildEnds)' (expected YYYY-MM-DD)"
        }
    }
    if ($null -eq $m.packages) { throw 'latest.json has no packages.' }
    $haveAny = $false
    foreach ($variant in @('cpu', 'cuda')) {
        $p = $m.packages.$variant
        if ($null -eq $p) { continue }
        $haveAny = $true
        $wantVersion = "$($m.release).1"
        if ($variant -eq 'cuda') { $wantVersion = "$($m.release).2" }
        if (-not $p.version -or ("$($p.version)" -notmatch '^\d+\.\d+\.\d+\.\d+$')) { throw "latest.json has a missing or bad packages.$variant.version." }
        if ("$($p.version)" -ne $wantVersion) { throw "latest.json packages.$variant.version is $($p.version); release $($m.release) builds the $variant package as $wantVersion." }
        if (-not $p.label -or ("$($p.label)" -ne "$($m.release)-$variant")) { throw "latest.json packages.$variant.label must be '$($m.release)-$variant' (got '$($p.label)')." }
        Test-LltFileName ([string]$p.name) "packages.$variant"
        Test-LltHttpsUrl ([string]$p.url) $AllowLocalHttp "packages.$variant"
        if ($null -eq $p.size -or ("$($p.size)" -notmatch '^\d+$') -or [long]$p.size -le 0) { throw "latest.json has a missing or bad packages.$variant.size." }
        Test-LltSha256 ([string]$p.sha256) "packages.$variant"
        if ($null -eq $p.freeBytes -or ("$($p.freeBytes)" -notmatch '^\d+$')) { throw "latest.json has a missing or bad packages.$variant.freeBytes." }
    }
    if (-not $haveAny) { throw 'latest.json lists no packages (cpu or cuda).' }
    if ($null -eq $m.dependencies) { throw 'latest.json has no dependencies.' }
    $deps = @($m.dependencies)
    if ($deps.Count -eq 0) { throw 'latest.json lists no framework dependencies.' }
    $index = 0
    foreach ($d in $deps) {
        Test-LltFileName ([string]$d.name) "dependencies[$index]"
        Test-LltHttpsUrl ([string]$d.url) $AllowLocalHttp "dependencies[$index]"
        if ($null -eq $d.size -or ("$($d.size)" -notmatch '^\d+$') -or [long]$d.size -le 0) { throw "latest.json has a missing or bad dependencies[$index].size." }
        Test-LltSha256 ([string]$d.sha256) "dependencies[$index]"
        $index++
    }
    return $m
}

# Driver major version from "621.40" (first number).
function Get-LltDriverMajor {
    param([string]$DriverVersion)
    if (([string]$DriverVersion) -match '^(\d+)') { return [int]$Matches[1] }
    return 0
}

# True when the card's compute capability is in the CTranslate2 build (cubins in ctranslate2.dll: sm_75, sm_86,
# sm_89, sm_120, so compute capability 7.5, 8.6, 8.9, 12.0) and the NVIDIA driver is at least 580 (the CUDA 13.x
# minimum under NVIDIA minor version compatibility; CUDA 13.1 is branch R590).
function Test-LltGpuSupportsCuda {
    param($Gpu)
    if ($null -eq $Gpu -or -not $Gpu.HasNvidia) { return $false }
    $cc = ([string]$Gpu.ComputeCapability).Trim()
    if (@('7.5', '8.6', '8.9', '12.0') -notcontains $cc) { return $false }
    return ((Get-LltDriverMajor ([string]$Gpu.DriverVersion)) -ge 580)
}

# Picks the card from nvidia-smi output lines ("name, driver, compute_cap"): the first supported one; when no card
# is supported the first NVIDIA card is returned so the reason can name it; no usable line means HasNvidia false.
function Select-LltGpuFromLines {
    param($Lines)
    $cards = @()
    $sawName = $false
    foreach ($line in @($Lines)) {
        $parts = @(([string]$line).Split(',') | ForEach-Object { $_.Trim() })
        if ($parts.Count -ge 2 -and $parts[0]) { $sawName = $true }
        if ($parts.Count -lt 3) { continue }
        if ($parts[2] -notmatch '^\d+\.\d+$') { continue }
        $cards += @{ HasNvidia = $true; Name = $parts[0]; DriverVersion = $parts[1]; ComputeCapability = $parts[2]; Note = '' }
    }
    foreach ($c in $cards) { if (Test-LltGpuSupportsCuda $c) { return $c } }
    if ($cards.Count -gt 0) { return $cards[0] }
    if ($sawName) {
        # An NVIDIA card answered, but without compute_cap: do not say there is no card.
        return @{ HasNvidia = $false; Name = ''; DriverVersion = ''; ComputeCapability = ''; Note = 'the NVIDIA driver is too old or its compute capability could not be read (nvidia-smi did not report compute_cap)' }
    }
    return @{ HasNvidia = $false; Name = ''; DriverVersion = ''; ComputeCapability = ''; Note = 'nvidia-smi.exe gave no usable NVIDIA card' }
}

# The nvidia-smi query gives the card, the driver version and the compute capability (e.g. 8.6). When nvidia-smi is
# missing or does not answer, HasNvidia is false and the suggestion is cpu: the script never claims CUDA without proof.
function Get-LltGpuInfo {
    $exe = Get-Command 'nvidia-smi.exe' -ErrorAction SilentlyContinue
    if (-not $exe) { return @{ HasNvidia = $false; Name = ''; DriverVersion = ''; ComputeCapability = ''; Note = 'no NVIDIA card was found (nvidia-smi.exe is not installed)' } }
    $lines = @()
    try { $lines = @(& $exe.Source --query-gpu=name,driver_version,compute_cap --format=csv,noheader 2>$null) } catch { return @{ HasNvidia = $false; Name = ''; DriverVersion = ''; ComputeCapability = ''; Note = 'nvidia-smi.exe failed' } }
    $info = Select-LltGpuFromLines $lines
    if ($info.HasNvidia) { return $info }
    if ($info.Note -match 'too old') { return $info }
    # The compute_cap query gave nothing usable: ask for the card without it, to tell an old driver from no card.
    $basic = @()
    try { $basic = @(& $exe.Source --query-gpu=name,driver_version --format=csv,noheader 2>$null) } catch { $basic = @() }
    foreach ($line in $basic) {
        $parts = @(([string]$line).Split(',') | ForEach-Object { $_.Trim() })
        if ($parts.Count -ge 2 -and $parts[0]) {
            return @{ HasNvidia = $false; Name = ''; DriverVersion = ''; ComputeCapability = ''; Note = 'the NVIDIA driver is too old or its compute capability could not be read (nvidia-smi did not report compute_cap)' }
        }
    }
    return $info
}

# Suggests the package from the GPU alone (LLT_VARIANT overrides). cuda only when Test-LltGpuSupportsCuda is true.
function Select-LltVariant {
    param($GpuInfo = $null, [string]$Forced = '')
    if ($Forced -and $Forced.Trim() -ne '') {
        $f = $Forced.Trim().ToLowerInvariant()
        if ($f -ne 'cpu' -and $f -ne 'cuda') { throw "LLT_VARIANT must be cpu or cuda (got '$Forced')." }
        return [pscustomobject]@{ Variant = $f; Reason = "chosen with LLT_VARIANT=$f" }
    }
    if ($null -eq $GpuInfo -or -not $GpuInfo.HasNvidia) {
        $why = 'no supported NVIDIA card was found'
        if ($null -ne $GpuInfo -and $GpuInfo.Note) { $why = [string]$GpuInfo.Note }
        return [pscustomobject]@{ Variant = 'cpu'; Reason = $why }
    }
    $cc = ([string]$GpuInfo.ComputeCapability).Trim()
    if (@('7.5', '8.6', '8.9', '12.0') -notcontains $cc) {
        return [pscustomobject]@{ Variant = 'cpu'; Reason = "the NVIDIA card ($($GpuInfo.Name)) has compute capability $cc; this CUDA build supports 7.5, 8.6, 8.9 and 12.0 only" }
    }
    $major = Get-LltDriverMajor ([string]$GpuInfo.DriverVersion)
    if ($major -lt 580) {
        return [pscustomobject]@{ Variant = 'cpu'; Reason = "the NVIDIA driver ($($GpuInfo.DriverVersion)) is older than 580, which CUDA 13.x needs" }
    }
    return [pscustomobject]@{ Variant = 'cuda'; Reason = "$($GpuInfo.Name), compute capability $cc, driver $($GpuInfo.DriverVersion)" }
}

# Suggestion plus what latest.json actually publishes (one or both packages). Returns Variant, Reason or Stop+Message.
#   forced variant missing from the manifest    -> stop
#   suggestion cuda but no cuda package        -> cpu, reason says no CUDA package is published yet
#   suggestion cpu and only cuda is published  -> stop with the reason the card cannot use CUDA
function Resolve-LltVariantChoice {
    param($GpuInfo, [string]$Forced = '', $Manifest, $Installed = @())
    $haveCpu = ($null -ne $Manifest.packages.cpu)
    $haveCuda = ($null -ne $Manifest.packages.cuda)
    if ($Forced -and $Forced.Trim() -ne '') {
        $pick = Select-LltVariant $GpuInfo $Forced
        if ($pick.Variant -eq 'cuda' -and -not $haveCuda) {
            return @{ Stop = $true; Variant = ''; Reason = ''; Message = 'The CUDA package is not published in latest.json yet. Only the CPU package is available. Nothing was changed.' }
        }
        if ($pick.Variant -eq 'cpu' -and -not $haveCpu) {
            return @{ Stop = $true; Variant = ''; Reason = ''; Message = 'The CPU package is not published in latest.json yet. Only the CUDA package is available. Nothing was changed.' }
        }
        return @{ Stop = $false; Variant = $pick.Variant; Reason = $pick.Reason; Message = '' }
    }
    # Running the line again keeps the package variant that is already installed (also across an update): an
    # installed release from 1.1.0 on whose fourth number is 1 or 2 keeps that variant, and a CUDA PC with cpu
    # installed must not be switched to cuda without being asked. The GPU suggestion is for a fresh install, and for
    # an old 1.0.0.x whose fourth number follows no rule.
    foreach ($e in @($Installed)) {
        if ($e.IsDevelopment) { continue }
        $v = [string]$e.Version
        if ($v -notmatch '^(\d+\.\d+\.\d+)\.(\d+)$') { continue }
        $installedRelease = $Matches[1]
        if ((Compare-LltRelease $installedRelease '1.1.0') -lt 0) { continue }
        $installedVariant = ''
        if ($Matches[2] -eq '1') { $installedVariant = 'cpu' }
        if ($Matches[2] -eq '2') { $installedVariant = 'cuda' }
        if (-not $installedVariant) { continue }
        if ($null -ne $Manifest.packages.$installedVariant) {
            return @{ Stop = $false; Variant = $installedVariant; Reason = "the $installedVariant package is the one already installed ($installedRelease-$installedVariant); an update keeps the variant"; Message = '' }
        }
        # The installed variant is not published for this release: never switch silently.
        $other = 'cuda'
        if ($installedVariant -eq 'cuda') { $other = 'cpu' }
        $msg = "The $installedVariant package of release $($Manifest.release) is not published in latest.json, but $installedRelease-$installedVariant is installed. Nothing was changed. To switch to the $other package on purpose, run:"
        if ($null -ne $Manifest.packages.$other) { $msg += "`n" + (Get-LltSwitchLine $other) }
        return @{ Stop = $true; Variant = ''; Reason = ''; Message = $msg }
    }
    $suggest = Select-LltVariant $GpuInfo ''
    if ($suggest.Variant -eq 'cuda' -and $haveCuda) { return @{ Stop = $false; Variant = 'cuda'; Reason = $suggest.Reason; Message = '' } }
    if ($haveCpu) {
        $why = $suggest.Reason
        if ($suggest.Variant -eq 'cuda') { $why = "no CUDA package is published yet; using the CPU package ($($suggest.Reason))" }
        return @{ Stop = $false; Variant = 'cpu'; Reason = $why; Message = '' }
    }
    return @{ Stop = $true; Variant = ''; Reason = '';
        Message = "Only the CUDA package is published in latest.json, and this PC cannot use it: $($suggest.Reason). Nothing was changed." }
}

function Get-LltLabelFromVersion {
    param([string]$Version)
    if ($Version -notmatch '^(\d+)\.(\d+)\.(\d+)\.(\d+)$') { return '' }
    $release = "$($Matches[1]).$($Matches[2]).$($Matches[3])"
    if ($Matches[4] -eq '1') { return "$release-cpu" }
    if ($Matches[4] -eq '2') { return "$release-cuda" }
    return $release
}

function Compare-LltRelease {
    param([string]$A, [string]$B)
    $pa = $A.Split('.')
    $pb = $B.Split('.')
    for ($i = 0; $i -lt 3; $i++) {
        $x = [int]$pa[$i]
        $y = [int]$pb[$i]
        if ($x -lt $y) { return -1 }
        if ($x -gt $y) { return 1 }
    }
    return 0
}

# What to do for the installed packages (each: Version, IsDevelopment) and the manifest, with the chosen variant.
# Kinds: Dev (stop), Same (already installed), Newer (installed release is newer: stop), Update (older release),
# Switch (other package of the same release: -ForceUpdateFromAnyVersion), Fresh (nothing installed).
function Get-LltInstalledAction {
    param($Installed, $Manifest, [string]$Variant)
    $entries = @($Installed)
    $pkg = $Manifest.packages.$Variant
    $label = [string]$pkg.label
    foreach ($e in $entries) {
        if ($e.IsDevelopment) {
            return @{
                Kind = 'Dev'; ForceUpdate = $false
                Message = 'A development copy of Live Local Translator is registered on this PC. This installer will not touch it. Remove it in Visual Studio or in Windows Settings > Apps, then run this command again.'
            }
        }
    }
    $kind = 'Fresh'
    $installedVersion = ''
    foreach ($e in $entries) {
        $v = [string]$e.Version
        if ($v -notmatch '^(\d+\.\d+\.\d+)\.(\d+)$') { continue }
        $cmp = Compare-LltRelease $Matches[1] ([string]$Manifest.release)
        if ($cmp -gt 0) { return @{ Kind = 'Newer'; ForceUpdate = $false; Message = "A newer version ($(Get-LltLabelFromVersion $v)) is already installed. This installer has $label and will not replace it. Nothing was changed." } }
        if ($cmp -eq 0) {
            $instVariant = ''
            if ($Matches[2] -eq '1') { $instVariant = 'cpu' }
            if ($Matches[2] -eq '2') { $instVariant = 'cuda' }
            if ($instVariant -eq $Variant) {
                $msg = "$label is already installed. Nothing was changed."
                $other = 'cuda'
                if ($Variant -eq 'cuda') { $other = 'cpu' }
                if ($null -ne $Manifest.packages.$other) {
                    $msg += " To switch to the $other package ($($Manifest.packages.$other.label)), paste this line:`n" + (Get-LltSwitchLine $other)
                }
                return @{ Kind = 'Same'; ForceUpdate = $false; Message = $msg }
            }
            $kind = 'Switch'
            $installedVersion = $v
        }
        elseif ($kind -eq 'Fresh') {
            $kind = 'Update'
            $installedVersion = $v
        }
    }
    return @{ Kind = $kind; ForceUpdate = ($kind -eq 'Switch'); Message = ''; InstalledVersion = $installedVersion }
}

function Get-LltInstalledPackages {
    $list = @()
    $found = @(Get-AppxPackage -Name '3d97a3a3-448e-40cc-a2b9-4a746d40ec01' -ErrorAction SilentlyContinue)
    foreach ($p in $found) { $list += @{ Version = [string]$p.Version; IsDevelopment = [bool]$p.IsDevelopmentMode } }
    return $list
}

function Get-LltFreeSpaceBytes {
    $drive = New-Object System.IO.DriveInfo($env:SystemDrive)
    return [long]$drive.AvailableFreeSpace
}

function Test-LltFreeSpace {
    param([long]$Available, [long]$Needed, [string]$Label, [long]$Already = 0)
    if (($Available + $Already) -lt $Needed) {
        throw ("Not enough free space on the system drive for {0}: it needs {1:N1} GB, and {2:N1} GB is free." -f $Label, ($Needed / 1GB), ($Available / 1GB))
    }
}

# Bytes already downloaded in a setup folder (a second run after a declined UAC prompt keeps them, so its free-space
# check counts them). Only regular files directly in that folder.
function Get-LltAlreadyDownloadedBytes {
    param([string]$Folder)
    $total = [long] 0
    if (Test-Path -LiteralPath $Folder) {
        foreach ($f in @(Get-ChildItem -LiteralPath $Folder -File -ErrorAction SilentlyContinue)) { $total += [long]$f.Length }
    }
    return $total
}

# True when the certificate thumbprint is in this PC's LocalMachine TrustedPeople store.
function Test-LltCertTrusted {
    param([string]$Thumbprint)
    return [bool](Test-Path -LiteralPath ('Cert:\LocalMachine\TrustedPeople\' + $Thumbprint))
}

function Format-LltPlanMessage {
    param([string]$Label, [string]$Variant, [string]$Reason, [long]$SizeBytes)
    $sizeText = ''
    if ($SizeBytes -ge 1GB) { $sizeText = "{0:N2} GB" -f ($SizeBytes / 1GB) } else { $sizeText = "{0:N0} MB" -f ($SizeBytes / 1MB) }
    return @(
        "Live Local Translator $Label will be installed ($Variant package, $sizeText download).",
        "Package choice: $Reason.",
        "A certificate will be added to this PC's Trusted People store, so this PC will trust any package signed with that key."
    )
}

function Get-LltSha256Lower {
    param([string]$Path)
    return (Get-FileHash -LiteralPath $Path -Algorithm SHA256).Hash.ToLowerInvariant()
}

# T-312: which curl / HTTP failures are worth another try. Connection-type curl errors only (DNS, connect, reset,
# partial body, timeout, SSL connect), and HTTP 408, 429 and 5xx. A certificate error (60), a protocol violation, a
# disk write error (23) or any other HTTP error (404 with --fail gives exit 22 and status 404) stops at once.
function Test-LltRetryableExit {
    param([int]$ExitCode)
    return @(5, 6, 7, 16, 18, 28, 35, 52, 55, 56, 92) -contains $ExitCode
}
function Test-LltRetryableHttp {
    param([string]$Status)
    if ($Status -notmatch '^[1-5][0-9][0-9]$') { return $false }
    $code = [int]$Status
    return ($code -eq 408) -or ($code -eq 429) -or (($code -ge 500) -and ($code -le 599))
}
# With --fail every HTTP error gives curl exit 22, so the status code comes from --write-out %{http_code}.
function Test-LltRetryableDownload {
    param([int]$ExitCode, [string]$HttpStatus = '')
    if ($ExitCode -eq 22) { return (Test-LltRetryableHttp $HttpStatus) }
    return (Test-LltRetryableExit $ExitCode)
}
# The retry wait in seconds. LLT_RETRY_WAIT_SCALE is the test hook (0 = return at once); default 1.
function Start-LltRetryWait {
    param([double]$Seconds)
    $scale = 1.0
    $text = [string]$env:LLT_RETRY_WAIT_SCALE
    if ($text -ne '') {
        $parsed = 0.0
        if ([double]::TryParse($text, [Globalization.NumberStyles]::Float, [Globalization.CultureInfo]::InvariantCulture, [ref]$parsed)) { $scale = $parsed }
    }
    $ms = [int]($Seconds * 1000 * $scale)
    if ($ms -gt 0) { Start-Sleep -Milliseconds $ms }
}

# Downloads one file with curl.exe to <folder>\<name>.part (resume, visible progress), checks size and SHA-256, and
# renames it to <name>. A full .part goes straight to the check. A mismatch deletes the .part and stops.
# T-312: the retry loop is our own. curl --retry does not cover exit 56 or 35 (connection reset during the body),
# --retry-all-errors is missing from older Windows curl, and curl's own retry can drop the bytes of the failed
# attempt. Each attempt starts curl with --continue-at -, so it continues from the current .part size.
function Get-LltVerifiedFile {
    param([string]$Url, [string]$Name, [long]$Size, [string]$Sha256, [string]$Folder, [bool]$AllowLocalHttp = $false)
    $final = Join-Path $Folder $Name
    $part = $final + '.part'
    $wantHash = $Sha256.ToLowerInvariant()
    if (Test-Path -LiteralPath $final) {
        if (((Get-Item -LiteralPath $final).Length -eq $Size) -and ((Get-LltSha256Lower $final) -eq $wantHash)) { return $final }
        Remove-Item -LiteralPath $final -Force
    }
    $full = $false
    if (Test-Path -LiteralPath $part) {
        if ((Get-Item -LiteralPath $part).Length -ge $Size) { $full = $true }
    }
    if (-not $full) {
        $curl = Get-Command 'curl.exe' -ErrorAction SilentlyContinue
        if (-not $curl) { throw 'curl.exe was not found.' }
        Write-Host "Downloading $Name ($Size bytes)..."
        # -q: ignore any .curlrc. --proto and --proto-redir pin https, so a redirect cannot leave https; http is
        # allowed only for the 127.0.0.1 test manifest.
        $proto = '=https'
        if ($AllowLocalHttp -and (([Uri]$Url).Host -eq '127.0.0.1')) { $proto = '=http,https' }
        # T-312 limits: waits 2, 5, 10, 20, 30 s, then 30 s. Stop after 6 attempts in a row that added no bytes; an
        # attempt that made the .part larger resets the count. A connect attempt gets 15 s; a transfer under
        # 1 KB/s for 30 s is a stalled connection (curl exit 28). Slow working links (well above 1 KB/s) never
        # trip the stall limit.
        $waits = @(2, 5, 10, 20, 30, 30)
        $attempts = 0
        $noProgress = 0
        while ($true) {
            $attempts++
            $before = 0
            if (Test-Path -LiteralPath $part) { $before = (Get-Item -LiteralPath $part).Length }
            # Progress stays visible: curl writes it to stderr; only the HTTP status code on stdout is captured.
            $eap = $ErrorActionPreference
            $ErrorActionPreference = 'Continue'
            try {
                $codeLines = & $curl.Source -q --location --fail --connect-timeout 15 --speed-limit 1024 --speed-time 30 --proto $proto --proto-redir $proto --continue-at - --output $part --write-out '%{http_code}' $Url
            }
            finally { $ErrorActionPreference = $eap }
            $curlExit = $LASTEXITCODE
            $httpStatus = ([string]::Join('', @($codeLines))).Trim()
            if ($curlExit -eq 0) { break }
            $after = 0
            if (Test-Path -LiteralPath $part) { $after = (Get-Item -LiteralPath $part).Length }
            $reason = "curl exit code $curlExit"
            if (($curlExit -eq 22) -and ($httpStatus -match '^[1-5][0-9][0-9]$')) { $reason = "HTTP $httpStatus (curl exit code 22)" }
            if (-not (Test-LltRetryableDownload $curlExit $httpStatus)) {
                throw "The download of $Name failed: $reason. Run the command again to resume it."
            }
            if ($after -gt $before) { $noProgress = 0 } else { $noProgress++ }
            if ($noProgress -ge 6) {
                throw "The download of $Name failed: 6 attempts in a row added no bytes ($reason). Run the command again to resume it."
            }
            $n = [Math]::Max(1, $noProgress)
            $delay = $waits[[Math]::Min($n - 1, $waits.Count - 1)]
            $atMb = [long][Math]::Round($after / 1000000.0)
            $totalMb = [long][Math]::Round($Size / 1000000.0)
            Write-Host ("Connection lost at {0} MB of {1} MB. Trying again in {2} seconds ({3} of {4})." -f $atMb, $totalMb, $delay, $n, 6)
            Start-LltRetryWait $delay
        }
    }
    # The check runs here, inside the download function, after this file has arrived and before the next one is
    # fetched. The caller prints "Downloading..." first.
    Write-Host 'Checking the downloaded files (this can take a few minutes)...'
    $got = (Get-Item -LiteralPath $part).Length
    if ($got -ne $Size) {
        Remove-Item -LiteralPath $part -Force
        throw "The download of $Name has the wrong size: got $got bytes, expected $Size. The partial file was deleted; run the command again."
    }
    $hash = Get-LltSha256Lower $part
    if ($hash -ne $wantHash) {
        Remove-Item -LiteralPath $part -Force
        throw "The download of $Name has the wrong SHA-256: it is not the published file. The partial file was deleted; run the command again."
    }
    Move-Item -LiteralPath $part -Destination $final -Force
    return $final
}

# Pure decision for the package signature, so tests can pass a status and a message in any language. Before the
# certificate is trusted, Authenticode reports UnknownError (the chain ends in a root that is not trusted) on every
# Windows language; that is accepted when the signer thumbprint equals the constant. Valid is accepted. HashMismatch,
# NotSigned and every other status are refused. Never match StatusMessage: it is localized.
function Test-LltSignerDecision {
    param([string]$Status, [string]$SignerThumbprint, [string]$Thumbprint, [string]$StatusMessage = '')
    # StatusMessage is accepted for the tests (a message in any language) and is never read: it is localized.
    if (-not $SignerThumbprint) { throw 'The package file is not signed.' }
    $thumb = ($SignerThumbprint -replace '\s', '').ToUpperInvariant()
    $want = ($Thumbprint -replace '\s', '').ToUpperInvariant()
    if ($thumb -ne $want) { throw "The package is signed with certificate $thumb, not the Live Local Translator certificate. The file was refused." }
    if ($Status -ne 'Valid' -and $Status -ne 'UnknownError') { throw "Bad signature on the package: $Status. The file was refused." }
}

# Step 8: reads the package signature and applies Test-LltSignerDecision. Add-AppxPackage verifies the signature
# itself against Trusted People after step 9; the SHA-256 and the signer thumbprint are already checked here.
function Test-LltMsixSigner {
    param([string]$Path, [string]$Thumbprint)
    $sig = Get-AuthenticodeSignature -LiteralPath $Path
    $signer = ''
    if ($sig.SignerCertificate) { $signer = [string]$sig.SignerCertificate.Thumbprint }
    Test-LltSignerDecision ([string]$sig.Status) $signer $Thumbprint
}

function Test-LltFrameworkSigner {
    param([string]$Path)
    $sig = Get-AuthenticodeSignature -LiteralPath $Path
    if (-not $sig.SignerCertificate -or $sig.Status -ne 'Valid') {
        throw "The framework file $(Split-Path -Leaf $Path) is not validly signed ($($sig.Status)). The file was refused."
    }
    if ($sig.SignerCertificate.Subject -notmatch '^CN=Microsoft Corporation') {
        throw "The framework file $(Split-Path -Leaf $Path) is not signed by Microsoft. The file was refused."
    }
}

# Step 9: one elevated PowerShell that only adds the public certificate to LocalMachine\TrustedPeople. The
# certificate bytes travel inside the command (encoded), never as a file path, so a file in a user folder cannot be
# swapped before the admin step.
function Add-LltCertificateElevated {
    param([string]$CertBase64)
    $cmd = "`$ErrorActionPreference = 'Stop'; `$c = New-Object System.Security.Cryptography.X509Certificates.X509Certificate2(,[Convert]::FromBase64String('" + $CertBase64 + "')); `$s = New-Object System.Security.Cryptography.X509Certificates.X509Store('TrustedPeople', 'LocalMachine'); `$s.Open('ReadWrite'); try { `$s.Add(`$c) } finally { `$s.Close() }"
    $encoded = [Convert]::ToBase64String([Text.Encoding]::Unicode.GetBytes($cmd))
    $psExe = Join-Path ([Environment]::SystemDirectory) 'WindowsPowerShell\v1.0\powershell.exe'
    $p = Start-Process -FilePath $psExe -Verb RunAs -ArgumentList @('-NoProfile', '-ExecutionPolicy', 'Bypass', '-EncodedCommand', $encoded) -Wait -PassThru
    if ($p.ExitCode -ne 0) { throw "the administrator step failed (exit code $($p.ExitCode))" }
}

function Get-LltAppRunning {
    return [bool](Get-Process -Name LiveLocalTranslator -ErrorAction SilentlyContinue)
}

# The full line a tester can paste to choose another package. It works in cmd.exe, in a PowerShell window and in
# Win+R: an outer PowerShell expands $env:LLT_VARIANT inside double quotes, so the inner command uses
# Set-Item Env:LLT_VARIANT, which has no dollar sign for either outer shell to touch.
function Get-LltSwitchLine {
    param([string]$Variant)
    if ($Variant -ne 'cpu' -and $Variant -ne 'cuda') { throw "Unknown package '$Variant'." }
    $inner = "Set-Item Env:LLT_VARIANT '$Variant'; irm https://llt-docs.vercel.app/install.ps1 | iex"
    return 'powershell -ExecutionPolicy Bypass -Command "' + $inner + '"'
}

# The step 5 question, one place so the tests can compare the exact text. ${Label} keeps the "?" out of the name.
function Get-LltQuestionText {
    param([string]$Label)
    return "Install ${Label}? Type Y to install, N to cancel, or the other package name (cpu / cuda) to change the package."
}

function Invoke-LltInstall {
    param(
        $OsInfo = $null,
        $GpuInfo = $null,
        $Installed = $null,
        [string]$Manifest = '',
        [string]$ManifestUrl = '',
        [datetime]$Today = [datetime]::MinValue,
        [string]$VariantOverride = '',
        [string[]]$Answer = @(),
        [switch]$DryRun,
        [string]$SetupRoot = '',
        $AppRunning = $null
    )
    $identityName = '3d97a3a3-448e-40cc-a2b9-4a746d40ec01'
    # The PUBLIC certificate of the existing 1.0.0.1 test package signer (CN=LENOVO). No private key.
    $certThumbprint = '24D44170B42D4237A71E0DA7B0E7B17C0F8C7829'
    $certBase64 = 'MIIDADCCAeigAwIBAgIQHjqp2lbScJZF7j13ggPaWDANBgkqhkiG9w0BAQsFADARMQ8wDQYDVQQDDAZMRU5PVk8wHhcNMjYxMjIyMDU0NTQ3WhcNMjgxMjIyMDU1NTQ2WjARMQ8wDQYDVQQDDAZMRU5PVk8wggEiMA0GCSqGSIb3DQEBAQUAA4IBDwAwggEKAoIBAQCqiUu91IRx9xyAIAdSioga31eLI8PPyVrsjX1VQEi8mmbo0aDs/mCgRfiogRu/RHYwK1QLk9AB4lye40pY/mVKUWCldUJOtOnyTDF4537Kqe4KkEBsPySdG0dQ5lURbwclfsignLQZfU5ySWmNQFa5xzVzc934jzCMJdfdJAhlwvk4yOleyz63ukKXpMbKRDdtVBIjstOg4I5+pzECQCLLvBHgNa4Ze/p/AmB3w/lcUXiBXOQc0obFlsNlrdVrOYuDPjho3B5cqSBSPJFsJPdIqPDKexJ843xFl2vRgBB5k8boc7PAijLy2HfEe9qhpJaI1YoAFR6ZArSD2n5YzOvFAgMBAAGjVDBSMA4GA1UdDwEB/wQEAwIHgDATBgNVHSUEDDAKBggrBgEFBQcDAzAMBgNVHRMBAf8EAjAAMB0GA1UdDgQWBBTcFQLYNxnWSkxQ5wBhsBGw+3uJNTANBgkqhkiG9w0BAQsFAAOCAQEARl5Vy2PA6oKrdJ1m+7CxBh0fudGY7QdEG9pWaen+0mrfV3L9RWUZNqdx5K6ZFEAOmFEZBimXJFg+hccxiGQLjwinUHNis9RsNVoOemwScU5I110vAwJvsIe2HsTGq+yhaDa+wDypiJnCNs++LrVoNTZgC2v9QrjyhRPEihUkXIFPF3/X+1XVB1AIt2iYGAyjRPN0eUOQVHM/iLBCmBc10Eb16oN+qJVZm5UZS0AXeIu60I7Jl6B+Zw32Zto1hsn7Ydx/zRhSyxKVTaOF6Fzsls1qKru3KtW3UAkNCw4D1qMUB20ViYYBsINke2X1dNXvEYfyP9dstBf2YTDtYex9wA=='

    # Options: environment variables under iex; parameters override them for the tests.
    $urlText = [string]$env:LLT_INSTALL_MANIFEST
    if (-not $urlText) { $urlText = 'https://llt-docs.vercel.app/latest.json' }
    if ($PSBoundParameters.ContainsKey('ManifestUrl')) { $urlText = $ManifestUrl }
    $isDry = ($env:LLT_INSTALL_DRYRUN -eq '1')
    if ($PSBoundParameters.ContainsKey('DryRun')) { $isDry = [bool]$DryRun }
    $forcedVariant = [string]$env:LLT_VARIANT
    if ($PSBoundParameters.ContainsKey('VariantOverride')) { $forcedVariant = $VariantOverride }
    $todayDate = (Get-Date).Date
    if ($PSBoundParameters.ContainsKey('Today')) { $todayDate = $Today.Date }
    # Answers: LLT_YES=1 answers Y once (takes the suggestion); -Answer passes a list for the tests (y, n, cpu, cuda).
    $answerQueue = $null
    if ($PSBoundParameters.ContainsKey('Answer')) {
        $answerQueue = New-Object System.Collections.Generic.Queue[string]
        foreach ($a in @($Answer)) { $answerQueue.Enqueue([string]$a) }
    }
    elseif ($env:LLT_YES -eq '1') {
        $answerQueue = New-Object System.Collections.Generic.Queue[string]
        $answerQueue.Enqueue('y')
    }
    $root = Join-Path ([string]$env:LOCALAPPDATA) 'LiveLocalTranslator-setup'
    if ($PSBoundParameters.ContainsKey('SetupRoot')) { $root = $SetupRoot }

    # --- 1. The PC
    if (-not $PSBoundParameters.ContainsKey('OsInfo')) { $OsInfo = Get-LltOsInfo }
    Test-LltOsInfo $OsInfo
    Test-LltManifestUrl $urlText
    $manifestHost = ([Uri]$urlText).Host
    $localTest = ($manifestHost -eq '127.0.0.1')

    # --- 2. The manifest
    if ($PSBoundParameters.ContainsKey('Manifest') -and $Manifest -ne '') {
        $manifestText = $Manifest
    }
    else {
        # The manifest is fetched with curl.exe and the same protocol rules as the files: https only, and a redirect
        # cannot leave https (http is allowed only for the 127.0.0.1 test manifest). Invoke-WebRequest would follow
        # a redirect from https to http.
        # T-312: the same retry rules with fewer attempts (4 in total, waits 2, 5, 10 s), always from the start.
        # The body goes to a temp file and curl's error text to another, so a failure is one plain line and never
        # PowerShell's NativeCommandError block.
        $curlExe = Get-Command 'curl.exe' -ErrorAction SilentlyContinue
        if (-not $curlExe) { throw 'curl.exe was not found.' }
        $mProto = '=https'
        if ($localTest) { $mProto = '=http,https' }
        $mWaits = @(2, 5, 10)
        $mAttempt = 0
        $manifestBody = Join-Path ([IO.Path]::GetTempPath()) ('llt-latest-' + [Guid]::NewGuid().ToString('N') + '.json')
        $manifestErr = $manifestBody + '.err'
        try {
            while ($true) {
                $mAttempt++
                $eap = $ErrorActionPreference
                $ErrorActionPreference = 'Continue'
                try {
                    $mcode = & $curlExe.Source -q --silent --show-error --fail --location --connect-timeout 15 --speed-limit 1024 --speed-time 30 --proto $mProto --proto-redir $mProto --output $manifestBody --write-out '%{http_code}' $urlText 2>$manifestErr
                }
                finally { $ErrorActionPreference = $eap }
                $mExit = $LASTEXITCODE
                $mHttp = ([string]::Join('', @($mcode))).Trim()
                if ($mExit -eq 0) { $manifestText = Get-Content -Raw -LiteralPath $manifestBody; break }
                $mReason = "curl exit code $mExit"
                if (($mExit -eq 22) -and ($mHttp -match '^[1-5][0-9][0-9]$')) { $mReason = "HTTP $mHttp (curl exit code 22)" }
                if (-not (Test-LltRetryableDownload $mExit $mHttp)) {
                    throw "Could not read latest.json from ${urlText}: $mReason."
                }
                if ($mAttempt -ge 4) {
                    throw "Could not read latest.json from ${urlText}: $mReason, still failing after 4 attempts."
                }
                $mDelay = $mWaits[[Math]::Min($mAttempt - 1, $mWaits.Count - 1)]
                Write-Host "Could not read latest.json yet ($mReason). Trying again in $mDelay seconds ($mAttempt of 3)."
                Start-LltRetryWait $mDelay
            }
        }
        finally { Remove-Item -LiteralPath $manifestBody, $manifestErr -Force -ErrorAction SilentlyContinue }
    }
    $m = Test-LltManifest $manifestText $localTest
    if ([int]$OsInfo.WindowsBuild -lt [int]$m.minBuild) {
        throw "Windows build $($m.minBuild) or later is required. This PC runs Windows build $($OsInfo.WindowsBuild)."
    }
    if ($m.PSObject.Properties.Name -contains 'testBuildEnds' -and $null -ne $m.testBuildEnds -and "$($m.testBuildEnds)" -ne '') {
        $ends = [datetime]::ParseExact([string]$m.testBuildEnds, 'yyyy-MM-dd', [Globalization.CultureInfo]::InvariantCulture)
        if ($todayDate -gt $ends) {
            Write-Host "This test build ended on $($m.testBuildEnds). A newer one is coming."
            return
        }
    }

    # --- The package: the installed package, the GPU suggestion and the manifest, LLT_VARIANT overrides
    if (-not $PSBoundParameters.ContainsKey('Installed')) { $Installed = Get-LltInstalledPackages }
    if (-not $PSBoundParameters.ContainsKey('GpuInfo')) { $GpuInfo = Get-LltGpuInfo }
    $resolved = Resolve-LltVariantChoice $GpuInfo $forcedVariant $m $Installed
    if ($resolved.Stop) { Write-Host $resolved.Message; return }
    $variant = [string]$resolved.Variant
    $variantReason = [string]$resolved.Reason

    # Steps 3, 4 and 5 repeat after the user changes the package at the question.
    $action = $null
    $pkg = $null
    $label = ''
    $installNow = $false
    while (-not $installNow) {
        $pkg = $m.packages.$variant
        $label = [string]$pkg.label

        # --- 3. An installed copy
        $action = Get-LltInstalledAction $Installed $m $variant
        if ($action.Kind -eq 'Dev' -or $action.Kind -eq 'Same' -or $action.Kind -eq 'Newer') {
            Write-Host $action.Message
            return
        }

        # --- 4. Free space (bytes already downloaded in the setup folder count, so a retry after a declined UAC
        # prompt does not fail)
        Test-LltFreeSpace (Get-LltFreeSpaceBytes) ([long]$pkg.freeBytes) $label (Get-LltAlreadyDownloadedBytes (Join-Path $root $label))

        # --- 5. Say what will happen, ask Y/N or the other package name
        foreach ($line in (Format-LltPlanMessage $label $variant $variantReason ([long]$pkg.size))) { Write-Host $line }
        if ($action.Kind -eq 'Update') { Write-Host "An older version is installed. It will be updated to $label." }
        if ($action.Kind -eq 'Switch') { Write-Host "The other package of release $($m.release) is installed. It will be switched to $label." }
        $question = Get-LltQuestionText $label
        $reply = ''
        if ($null -ne $answerQueue) {
            if ($answerQueue.Count -gt 0) { $reply = $answerQueue.Dequeue() } else { $reply = 'n' }
        }
        else {
            $reply = Read-Host $question
        }
        $r = ([string]$reply).Trim().ToLowerInvariant()
        if ($r -eq 'y' -or $r -eq 'yes') { $installNow = $true }
        elseif ($r -eq 'n' -or $r -eq 'no' -or $r -eq '') { Write-Host 'Cancelled. Nothing was changed.'; return }
        elseif ($r -eq 'cpu' -or $r -eq 'cuda') {
            if ($r -eq $variant) { continue }
            if ($null -eq $m.packages.$r) { Write-Host "The $r package is not published in latest.json yet."; continue }
            if ($r -eq 'cuda' -and -not (Test-LltGpuSupportsCuda $GpuInfo)) {
                $why = (Select-LltVariant $GpuInfo '').Reason
                Write-Host "Warning: the CUDA package needs an NVIDIA card from compute capability 7.5, 8.6, 8.9 or 12.0 with driver 580 or newer. This PC does not meet that ($why), so the app would fall back to the CPU."
            }
            $variant = $r
            $variantReason = 'chosen at the question'
        }
        else {
            Write-Host 'Please type Y, N, cpu or cuda.'
        }
    }

    # An open app blocks an update or a switch. The script asks; it never closes the app.
    if (-not $PSBoundParameters.ContainsKey('AppRunning')) { $AppRunning = Get-LltAppRunning }
    if ($AppRunning -and ($action.Kind -eq 'Update' -or $action.Kind -eq 'Switch')) {
        if ($null -ne $answerQueue) { throw 'Live Local Translator is open. Close it, then run the command again. This installer never closes it for you.' }
        [void](Read-Host 'Live Local Translator is open. Close it, then press Enter to continue')
        if (Get-LltAppRunning) { throw 'Live Local Translator is still open. Close it, then run the command again. This installer never closes it for you.' }
    }

    # --- 6 and 7. Download to the setup folder, check size and SHA-256, rename
    $folder = Join-Path $root $label
    if (-not (Test-Path -LiteralPath $folder)) { New-Item -ItemType Directory -Path $folder -Force | Out-Null }
    Write-Host 'Downloading...'
    $pkgPath = Get-LltVerifiedFile ([string]$pkg.url) ([string]$pkg.name) ([long]$pkg.size) ([string]$pkg.sha256) $folder $localTest
    $depPaths = @()
    foreach ($d in @($m.dependencies)) {
        $depPaths += Get-LltVerifiedFile ([string]$d.url) ([string]$d.name) ([long]$d.size) ([string]$d.sha256) $folder $localTest
    }

    # --- 8. Signers. Real checks stay on in a dry run; they are skipped only for the test manifest on 127.0.0.1.
    if ($localTest -and $isDry) {
        Write-Host 'Test manifest on 127.0.0.1 in a dry run: signature checks skipped.'
    }
    else {
        Test-LltMsixSigner $pkgPath $certThumbprint
        foreach ($dep in $depPaths) { Test-LltFrameworkSigner $dep }
        Write-Host 'Signers checked.'
    }

    # --- Dry run stops before step 9.
    if ($isDry) {
        Write-Host "Dry run: steps 1 to 8 passed for $label. Stopping before the certificate step (LLT_INSTALL_DRYRUN=1)."
        return
    }

    # --- 9. The certificate (one elevated PowerShell that only adds it)
    if (-not (Test-LltCertTrusted $certThumbprint)) {
        Write-Host "Adding the Live Local Translator certificate to this PC's Trusted People store. Windows will ask for administrator permission."
        try { Add-LltCertificateElevated $certBase64 }
        catch { Write-Host "The certificate was not added: $($_.Exception.Message). The app was not installed. The downloaded files stay in $folder, so you can run the line again without a new download."; return }
        if (-not (Test-LltCertTrusted $certThumbprint)) { Write-Host "The certificate was not added. The app was not installed. The downloaded files stay in $folder, so you can run the line again without a new download."; return }
    }

    # --- 10. Install as the normal user, never elevated
    $addArgs = @{ Path = $pkgPath; DependencyPath = $depPaths }
    if ($action.ForceUpdate) { $addArgs['ForceUpdateFromAnyVersion'] = $true }
    try { Add-AppxPackage @addArgs -ErrorAction Stop }
    catch {
        throw "Add-AppxPackage failed: $($_.Exception.Message) The Live Local Translator certificate ($certThumbprint) stays in this PC's Trusted People store. To remove it: open certlm.msc, Trusted People > Certificates, and delete the certificate with that thumbprint."
    }

    # --- 11. Check, delete only the setup files this script made, and say how to start and uninstall
    $after = @(Get-AppxPackage -Name $identityName -ErrorAction SilentlyContinue)
    $installedNow = $false
    $familyName = ''
    foreach ($p in $after) {
        if ([string]$p.Version -eq [string]$pkg.version) { $installedNow = $true; $familyName = [string]$p.PackageFamilyName }
    }
    if (-not $installedNow) { throw "Windows does not list Live Local Translator $label after the install. Nothing was removed." }
    foreach ($path in @($pkgPath) + @($depPaths)) {
        if ($path -and (Test-Path -LiteralPath $path)) { Remove-Item -LiteralPath $path -Force }
    }
    if (@(Get-ChildItem -LiteralPath $folder -ErrorAction SilentlyContinue).Count -eq 0) { Remove-Item -LiteralPath $folder -Force }
    if (@(Get-ChildItem -LiteralPath $root -ErrorAction SilentlyContinue).Count -eq 0) { Remove-Item -LiteralPath $root -Force }
    Write-Host "Live Local Translator $label is installed."
    Write-Host 'Start it from the Start menu (Live Local Translator).'
    if ($familyName) { Write-Host "Or run: explorer.exe shell:AppsFolder\$familyName!App" }
    Write-Host 'To uninstall: open Windows Settings > Apps > Installed apps, select Live Local Translator, and choose Uninstall.'
    Write-Host "The certificate stays in Trusted People. To remove it too, delete the certificate with thumbprint $certThumbprint from the Trusted People store (certlm.msc)."
}

Invoke-LltInstall
