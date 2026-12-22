$ErrorActionPreference = 'Stop'

$text = (Get-Content -LiteralPath (Join-Path $PSScriptRoot '..' '.github' 'workflows' 'default.yml') -Raw) -replace "`r", ''

function Assert([bool] $Condition, [string] $Message) { if (-not $Condition) { throw $Message } }

# Token callers need no changes; OIDC callers need no secret.
Assert ($text -match "(?m)^      use-oidc:\n        description: .+\n        required: false\n        type: boolean\n        default: false$") 'use-oidc must be an optional boolean that defaults to false.'
Assert ($text -match "(?m)^      CODECOV_TOKEN:\n        description: .+\n        required: false$") 'CODECOV_TOKEN must be optional.'

Assert ($text -match "(?m)^      upload-test-results:\n        description: .+\n        required: false\n        type: boolean\n        default: false$") 'upload-test-results must be an optional boolean that defaults to false.'

# A permissions key here would either break token callers or strip id-token from OIDC callers.
Assert ($text -notmatch '(?m)^\s*permissions:') 'Permissions must be left to the calling job.'

# Forwarding: checkout ref stays separate from the reporting identity.
$scan = [regex]::Match($text, '(?m)^        uses: codebeltnet/codecov-scan@v1\n        with:\n(?<with>(?:          .*(?:\n|\z))+)').Groups['with'].Value
Assert ($scan.Length -gt 0) 'The workflow must use the released codebeltnet/codecov-scan@v1.'
$expected = [ordered]@{
  'token' = 'secrets.CODECOV_TOKEN'
  'use-oidc' = 'inputs.use-oidc'
  'repository' = 'inputs.repository'
  'configuration' = 'inputs.configuration'
  'branch' = 'inputs.branch'
  'commit' = 'inputs.commit'
  'fail-on-error' = 'inputs.fail-on-error'
  'upload-test-results' = 'inputs.upload-test-results'
}
foreach ($entry in $expected.GetEnumerator()) {
  Assert ($scan.Contains("          $($entry.Key): `${{ $($entry.Value) }}")) "$($entry.Key) must be forwarded from $($entry.Value)."
}
Assert (-not $scan.Contains('inputs.ref')) 'The checkout ref must not affect the reporting identity.'
Assert ($text.Contains("          ref: `${{ inputs.ref }}")) 'The requested ref must be checked out.'

Write-Host 'Codecov reusable workflow contract passed.'
