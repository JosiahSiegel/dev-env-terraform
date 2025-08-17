@echo off
REM Pre-build cache layers before opening in DevContainer (Windows)
REM This ensures all cache layers are available for the DevContainer build

echo Pre-building cache layers for DevContainer...
echo This will take 10-15 minutes on first run, but will make all future builds much faster.
echo.

cd /d "%~dp0"

REM Build each stage separately to create cache layers
echo =========================================
echo Building stage: base-tools
echo =========================================
docker build --target base-tools --tag terraform-dev:base-tools -f Dockerfile . || goto :error

echo =========================================
echo Building stage: go-tools
echo =========================================
docker build --target go-tools --tag terraform-dev:go-tools --cache-from terraform-dev:base-tools -f Dockerfile . || goto :error

echo =========================================
echo Building stage: protobuf-tools
echo =========================================
docker build --target protobuf-tools --tag terraform-dev:protobuf-tools --cache-from terraform-dev:go-tools -f Dockerfile . || goto :error

echo =========================================
echo Building stage: terraform-tools
echo =========================================
docker build --target terraform-tools --tag terraform-dev:terraform-tools --cache-from terraform-dev:protobuf-tools -f Dockerfile . || goto :error

echo =========================================
echo Building stage: cloud-tools
echo =========================================
docker build --target cloud-tools --tag terraform-dev:cloud-tools --cache-from terraform-dev:terraform-tools -f Dockerfile . || goto :error

echo =========================================
echo Building stage: hashicorp-tools
echo =========================================
docker build --target hashicorp-tools --tag terraform-dev:hashicorp-tools --cache-from terraform-dev:cloud-tools -f Dockerfile . || goto :error

echo =========================================
echo Building stage: testing-tools
echo =========================================
docker build --target testing-tools --tag terraform-dev:testing-tools --cache-from terraform-dev:hashicorp-tools -f Dockerfile . || goto :error

echo =========================================
echo Building stage: runtime
echo =========================================
docker build --target runtime --tag terraform-dev:runtime --cache-from terraform-dev:testing-tools -f Dockerfile . || goto :error

REM Tag the final runtime stage as the main image
docker tag terraform-dev:runtime terraform-dev:latest

echo =========================================
echo Pre-build complete!
echo =========================================
echo.
echo Cache layers created:
echo   - terraform-dev:base-tools
echo   - terraform-dev:go-tools
echo   - terraform-dev:protobuf-tools
echo   - terraform-dev:terraform-tools
echo   - terraform-dev:cloud-tools
echo   - terraform-dev:hashicorp-tools
echo   - terraform-dev:testing-tools
echo   - terraform-dev:runtime
echo   - terraform-dev:latest
echo.
echo You can now open the project in VS Code and use 'Reopen in Container'.
echo The DevContainer build will use these cached layers for fast building.
goto :end

:error
echo Failed to build stage. Please check the error above.
exit /b 1

:end