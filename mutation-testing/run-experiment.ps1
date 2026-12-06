param(
    [Parameter(Mandatory = $true)]
    [ValidateSet('Manual', 'Major')]
    [string]$Experiment,
    [Parameter(Mandatory = $true)]
    [string]$JUnitConsole,
    [string]$JavaHome = $env:JAVA_HOME,
    [string]$MajorJar
)

$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $PSScriptRoot
$console = (Resolve-Path -LiteralPath $JUnitConsole).Path
if (-not $JavaHome) { throw 'Set JAVA_HOME or pass -JavaHome.' }
$jdkBin = Join-Path (Resolve-Path -LiteralPath $JavaHome).Path 'bin'
$java = Join-Path $jdkBin 'java.exe'
$javac = Join-Path $jdkBin 'javac.exe'
$original = Join-Path $root 'src/main/java/org/example/Multiplu.java'

# Keep each run's classes and reports together under target.
$runId = Get-Date -Format 'yyyyMMdd-HHmmss-fff'
$output = Join-Path $root "target/mutation-testing/$Experiment/$runId"
$testClasses = Join-Path $output 'test-classes'
$baseline = Join-Path $output 'baseline'
New-Item -ItemType Directory -Path $testClasses, $baseline -Force | Out-Null

$suites = [ordered]@{
    EquivalencePartitioningTest = 7
    BoundaryValueAnalysisTest = 17
    CauseEffectGraphingTest = 4
    MCDCTest = 3
}
$testSources = @($suites.Keys | ForEach-Object {
    Join-Path $root "src/test/java/org/example/$_.java"
})

# Compile the tests once so every run uses the same test classes.
& $javac -encoding UTF-8 -d $baseline $original
if ($LASTEXITCODE -ne 0) { throw 'The original did not compile.' }
& $javac -encoding UTF-8 -cp "$console;$baseline" -d $testClasses @testSources
if ($LASTEXITCODE -ne 0) { throw 'The test sources did not compile.' }

function Invoke-JUnit($classes, $id, $selection, $expectedCount) {
    $report = Join-Path $output "junit/$id/$selection".Replace('#', '-')
    New-Item -ItemType Directory -Path $report -Force | Out-Null
    $selector = '--select-class'
    if ($selection.Contains('#')) { $selector = '--select-method' }

    & $java -jar $console execute --disable-ansi-colors --include-engine junit-jupiter `
        --class-path "$classes;$testClasses" $selector "org.example.$selection" `
        --fail-if-no-tests --reports-dir $report > (Join-Path $report 'console.txt')
    $exitCode = $LASTEXITCODE
    $xmlFile = Join-Path $report 'TEST-junit-jupiter.xml'
    if ($exitCode -notin 0, 1 -or -not (Test-Path -LiteralPath $xmlFile)) {
        throw "JUnit did not finish normally for $id / $selection. See $report."
    }

    # Check that JUnit ran the expected tests before counting a failure as a kill.
    $suite = ([xml](Get-Content -LiteralPath $xmlFile -Raw)).testsuite
    $failures = [int]$suite.failures + [int]$suite.errors
    if ([int]$suite.tests -ne $expectedCount -or [int]$suite.skipped -ne 0 -or
        ($exitCode -eq 1) -ne ($failures -gt 0)) {
        throw "Unexpected JUnit results for $id / $selection. See $report."
    }

    $status = 'SURVIVED'
    if ($id -eq 'original') { $status = 'PASSED' }
    if ($failures -gt 0) { $status = 'KILLED' }
    [pscustomobject]@{
        Mutant = $id
        Test = $selection
        TestsRun = [int]$suite.tests
        TestsFailed = $failures
        Status = $status
    }
}

if ($Experiment -eq 'Manual') {
    $cases = [ordered]@{
        'EquivalencePartitioningTest#testEP1_BothPropertiesSatisfied' = 1
        'EquivalencePartitioningTest#testEP6_AllElementsSatisfy' = 1
    }
    $mutantFolders = Get-ChildItem -LiteralPath (Join-Path $PSScriptRoot 'manual') -Directory
    $mutantSources = $mutantFolders | ForEach-Object {
        [pscustomobject]@{ Id = $_.Name; Source = Join-Path $_.FullName 'Multiplu.java' }
    }
} else {
    if (-not $MajorJar) { throw 'Pass -MajorJar pointing to Major 3.0.1 lib/major.jar.' }
    $major = (Resolve-Path -LiteralPath $MajorJar).Path
    # Major needs access to Java compiler internals to change the source tree.
    $opens = 'api', 'code', 'comp', 'file', 'jvm', 'main', 'processing', 'tree', 'util' |
        ForEach-Object { "--add-opens=jdk.compiler/com.sun.tools.javac.$_=ALL-UNNAMED" }
    $compilerOpens = $opens | ForEach-Object { "-J$_" }
    Copy-Item -LiteralPath (Join-Path $PSScriptRoot 'major.mml') -Destination $output
    Push-Location $output
    try {
        # Compile the rules, then ask Major to export one Java file per mutant.
        & $java @opens -jar $major --mmlc major.mml
        if ($LASTEXITCODE -ne 0) { throw 'Major could not compile major.mml.' }
        New-Item -ItemType Directory -Path 'instrumented' | Out-Null
        & $javac @compilerOpens -cp $major `
            '-Xplugin:MajorPlugin mml:major.mml.bin export.mutants strict.checks' `
            -d instrumented $original
        if ($LASTEXITCODE -ne 0) { throw 'Major could not generate mutants. Use JDK 11.' }
    } finally {
        Pop-Location
    }

    # Each entry in the Major log starts with the ID of an exported mutant.
    $cases = $suites
    $mutantSources = Get-Content -LiteralPath (Join-Path $output 'mutants.log') | ForEach-Object {
        $id = ($_ -split ':', 2)[0]
        [pscustomobject]@{ Id = $id; Source = Join-Path $output "mutants/$id/org/example/Multiplu.java" }
    }
}

if (-not $mutantSources) { throw 'No mutants found.' }
$results = @(
    # Check the original before testing any mutant.
    foreach ($case in $cases.Keys) {
        $result = Invoke-JUnit $baseline 'original' $case $cases[$case]
        if ($result.TestsFailed -ne 0) { throw "The baseline failed for $case." }
        if ($Experiment -eq 'Manual') { $result }
    }
    # Use one implementation at a time with the shared test classes.
    foreach ($mutant in $mutantSources) {
        $classes = Join-Path $output "classes/$($mutant.Id)"
        New-Item -ItemType Directory -Path $classes -Force | Out-Null
        & $javac -encoding UTF-8 -d $classes $mutant.Source
        if ($LASTEXITCODE -ne 0) { throw "Mutant $($mutant.Id) did not compile." }
        foreach ($case in $cases.Keys) {
            Invoke-JUnit $classes $mutant.Id $case $cases[$case]
        }
    }
)

$results | Export-Csv -LiteralPath (Join-Path $output 'results.csv') -NoTypeInformation -Encoding UTF8
if ($Experiment -eq 'Major') {
    # Each suite has one result per mutant, even if several of its tests fail.
    foreach ($case in $cases.Keys) {
        $rows = @($results | Where-Object Test -eq $case)
        $killed = @($rows | Where-Object Status -eq 'KILLED').Count
        '{0}: {1}/{2} killed ({3:P2})' -f $case, $killed, $rows.Count, ($killed / $rows.Count)
    }
} else {
    $results | Format-Table -AutoSize
}
Write-Host "Reports: $output"
