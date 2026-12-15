param(
    [string]$OutputPath = 'artifacts/packages'
)

$ErrorActionPreference = 'Stop'
$repoRoot = Split-Path $PSScriptRoot -Parent
$projectPath = Join-Path $repoRoot 'IKVM11.net6.csproj'
if (-not [IO.Path]::IsPathRooted($OutputPath)) {
    $OutputPath = Join-Path $repoRoot $OutputPath
}

# Generate dependency groups and the file list through the SDK, then complete
# its explicit assembly reference groups before writing the final package.
$stagingPath = Join-Path $repoRoot 'obj/IKVM11/manifest-package'
& dotnet pack $projectPath -c Release -o $stagingPath `
    --source https://api.nuget.org/v3/index.json --disable-build-servers `
    -p:NuGetAudit=false -p:NoPackageAnalysis=true
if ($LASTEXITCODE -ne 0) { throw 'IKVM11 nuspec generation failed.' }

[xml]$project = Get-Content -LiteralPath $projectPath -Raw
$version = $project.SelectSingleNode('/Project/PropertyGroup/PackageVersion').InnerText
$nuspecPath = Join-Path $repoRoot "obj/IKVM11/Release/IKVM11.$version.nuspec"
[xml]$nuspec = Get-Content -LiteralPath $nuspecPath -Raw
$metadata = $nuspec.DocumentElement.SelectSingleNode('*[local-name()="metadata"]')
$namespace = $nuspec.DocumentElement.NamespaceURI
$oldReferences = $metadata.SelectSingleNode('*[local-name()="references"]')
if ($null -ne $oldReferences) { [void]$metadata.RemoveChild($oldReferences) }
$references = $nuspec.CreateElement('references', $namespace)
foreach ($framework in @('net6.0', 'net8.0')) {
    $group = $nuspec.CreateElement('group', $namespace)
    $group.SetAttribute('targetFramework', $framework)
    foreach ($assembly in @('IKVM.CoreLib.dll', 'IKVM.Runtime.dll', 'IKVM.Java.dll')) {
        $reference = $nuspec.CreateElement('reference', $namespace)
        $reference.SetAttribute('file', $assembly)
        [void]$group.AppendChild($reference)
    }
    [void]$references.AppendChild($group)
}
[void]$metadata.AppendChild($references)
$publishNuspecPath = Join-Path $repoRoot "obj/IKVM11/Release/IKVM11.$version.publish.nuspec"
$nuspec.Save($publishNuspecPath)

# Pack the completed manifest, preserving SDK-generated dependency versions.
& dotnet pack $projectPath -c Release -o $OutputPath --no-build --no-restore `
    --disable-build-servers "-p:NuspecFile=$publishNuspecPath"
if ($LASTEXITCODE -ne 0) { throw 'IKVM11 package creation failed.' }
Write-Output (Join-Path $OutputPath "IKVM11.$version.nupkg")
