$ErrorActionPreference = "Stop"

Write-Host "::group::Setup CONDA"
$Env:Path += ";$Env:CONDA\condabin"
conda.bat init powershell
conda.bat init bash
Write-Host "::endgroup::"

Write-Host "::group::Installing common deps"
# We cannot use conda channels due to licenses, use conda-forge
conda.bat config --prepend channels conda-forge
conda.bat config --append channels nodefaults
conda.bat config --remove channels defaults
conda.bat config --system --remove channels defaults
conda.bat config --show channels
conda.bat config --set channel_priority strict
conda.bat env create -f ".github\scripts\conda-env-win.yml"
if ($LASTEXITCODE -ne 0) { throw "conda env create failed with exit code $LASTEXITCODE" }
conda.bat list --export > "conda-env.txt"
Write-Host "::endgroup::"

# Expose the environment to the following steps
"$Env:CONDA\envs\diy\Library\bin" | Out-File -Append -Encoding utf8 $Env:GITHUB_PATH
"CMAKE_PREFIX_PATH=$Env:CONDA\envs\diy\Library" | Out-File -Append -Encoding utf8 $Env:GITHUB_ENV
