# Reusable Workflows for Codecov by Sentry

This repository contains reusable workflows for integrating Codecov by Sentry into your CI/CD pipeline.

> These workflows is part of the Codebelt umbrella and ensures a consistent way of: 
> 
> - Defining your CI/CD pipeline 
> - Structuring your repository
> - Keeping your codebase small and feasible
> - Writing clean and maintainable code
> - Deploying your code to different environments
> - Automating as much as possible
>
> A paved path to excel as a DevSecOps Engineer.

## Available Workflows

- [default.yml](.github/workflows/default.yml) - the default workflow that:
  - [fetches the codebase](https://github.com/codebeltnet/git-checkout),
  - [runs the Codecov by Sentry analysis](https://github.com/codebeltnet/codecov-scan).

### Usage

To call this workflow in your GitHub repository, you can follow these steps:

```yaml
codecov:
    uses: codebeltnet/jobs-codecov/.github/workflows/default.yml@v1
```

### Inputs

```yaml
with:
  # The fully qualified name of the repository, including owner, e.g. codebeltnet/xunit.
  repository:
  # The path to the Codecov YAML configuration file.
  # Defaults to .codecov/codecov.yml.
  configuration: .codecov/codecov.yml
  # The branch, tag, or SHA to analyze. Defaults to the triggering ref.
  ref: main
  # Optional reporting identity, independent of checkout ref.
  # Omit to retain Codecov's automatic branch and commit detection.
  branch: ''
  commit: ''
  # Fail the job on upload errors. Existing callers retain the default false.
  fail-on-error: false
  # Authenticate with GitHub OpenID Connect instead of CODECOV_TOKEN.
  # Requires id-token: write on the calling job.
  use-oidc: false
  # Upload test results to Codecov Test Analytics in addition to coverage.
  # Requires JUnit XML reports in the TestResults* artifacts.
  upload-test-results: false
  # The maximum time in minutes to allow the job to run. Default is 15 minutes.
  timeout-minutes: 15
```

For post-release assurance, set `ref` and `commit` to the exact released tag's commit SHA, and `branch` to `main`. `ref` controls checkout; `branch` and `commit` are forwarded through `codecov-scan` to the official action's `override_branch` and `override_commit` inputs. Existing callers can omit both new inputs to retain their current behavior.

### Coverage and Test Analytics

Coverage shows which code your tests execute and is always uploaded. [Test Analytics](https://docs.codecov.com/docs/test-analytics) shows failures, flakiness and duration of the tests themselves, and is uploaded when `upload-test-results` is `true`.

Test Analytics accepts JUnit XML only; TRX is not supported. Both uploads use the same `TestResults*` artifacts, authentication, `branch` and `commit`. If no usable JUnit XML report is found, the job fails when `fail-on-error` is `true` and otherwise warns. No additional permissions or secrets are needed.

See [codecov-scan](https://github.com/codebeltnet/codecov-scan#coverage-and-test-analytics) for report selection and how to generate JUnit XML with .NET.

### Secrets

```yaml
secrets:
  # Required unless use-oidc is true.
  CODECOV_TOKEN: ${{ secrets.CODECOV_TOKEN }}
```

### Authentication and permissions

OIDC is recommended for new consumers because it needs no long-lived secret. Set `use-oidc: true` and grant `id-token: write` on the calling job only, not on the whole workflow. Any `CODECOV_TOKEN` is then ignored.

Without `use-oidc`, the workflow uses `CODECOV_TOKEN` and needs only `contents: read`. There is no fallback: missing credentials or permissions fail the job.

This workflow declares no permissions of its own, so the job receives what the caller grants. If the caller is itself a reusable workflow, every calling job in the chain must grant `id-token: write`.

Skip this job for pull requests from forks. They receive neither secrets nor OIDC tokens. Dependabot pull requests are similarly restricted by default.

### Outputs

This workflow has no outputs.

### Examples

#### Pull request coverage with OIDC

Leave `branch` and `commit` empty so Codecov detects the pull request.

```yaml
jobs:
  codecov:
    needs: [build,test]
    if: ${{ github.event.pull_request.head.repo.full_name == github.repository && github.actor != 'dependabot[bot]' }}
    permissions:
      contents: read
      id-token: write
    uses: codebeltnet/jobs-codecov/.github/workflows/default.yml@v1
    with:
      repository: codebeltnet/xunit
      use-oidc: true
      fail-on-error: true
```

#### Pull request coverage and Test Analytics with OIDC

```yaml
jobs:
  codecov:
    needs: [build,test]
    if: ${{ github.event.pull_request.head.repo.full_name == github.repository && github.actor != 'dependabot[bot]' }}
    permissions:
      contents: read
      id-token: write
    uses: codebeltnet/jobs-codecov/.github/workflows/default.yml@v1
    with:
      repository: codebeltnet/xunit
      use-oidc: true
      upload-test-results: true
      fail-on-error: true
```

#### Main branch reporting after publishing

The artifacts must come from the same workflow run. In a tag-triggered release, `github.sha` is the released commit.

```yaml
jobs:
  codecov:
    needs: [test,publish]
    permissions:
      contents: read
      id-token: write
    uses: codebeltnet/jobs-codecov/.github/workflows/default.yml@v1
    with:
      repository: codebeltnet/xunit
      ref: ${{ github.sha }}
      branch: main
      commit: ${{ github.sha }}
      use-oidc: true
      upload-test-results: true
      fail-on-error: true
```

#### Coverage with an upload token

```yaml
jobs:
  codecov:
    needs: [build,test]
    permissions:
      contents: read
    uses: codebeltnet/jobs-codecov/.github/workflows/default.yml@v1
    with:
      repository: codebeltnet/xunit
    secrets:
      CODECOV_TOKEN: ${{ secrets.CODECOV_TOKEN }}
```

#### Coverage and Test Analytics with an upload token

```yaml
jobs:
  codecov:
    needs: [build,test]
    permissions:
      contents: read
    uses: codebeltnet/jobs-codecov/.github/workflows/default.yml@v1
    with:
      repository: codebeltnet/xunit
      upload-test-results: true
      fail-on-error: true
    secrets:
      CODECOV_TOKEN: ${{ secrets.CODECOV_TOKEN }}
```

To migrate, add `id-token: write` to the calling job, set `use-oidc: true` and remove `secrets`.

## Contributing to Reusable Workflows for Codecov

Contributions are welcome! 
Feel free to submit issues, feature requests, or pull requests to help improve these workflows.

## License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.
