# Changelog

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/), and this brick adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [Unreleased]

## [1.1.4] - 2026-12-25

- Changed: shaders are written in Slang.
- Added: small, blended and masked draws no longer take part in the depth prepass.
- Changed: .NET 11.
- Fixed: hidden draws far from the camera were almost never rejected.

## [1.0.4] - 2026-11-14

- Fixed: tests build against Turian 5

## [1.0.3]

- Changed: brick workflows and publisher secret setup.
- Fixed: forward release environment secrets to the reusable workflow.

## [1.0.2] - 2026-10-22

- Fixed: sources and tests build in CI, where unused usings are errors.

## [1.0.1] - 2026-10-22

- Added: Bricks v2 roles and baked twin workflow.

## [1.0.0]

- First commit
