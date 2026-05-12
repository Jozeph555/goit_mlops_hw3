# Docker Image Comparison Report (Fat vs. Slim)

## 1. Image Size
*   **Fat:** 3.08 GB – Excessively large due to the full base image and build-time overhead.
*   **Slim:** 1.23 GB – Significantly reduced (~60% smaller) by using the `python:3.13-distroless` base and multi-stage builds.

## 2. Layer Count
*   **Fat:** 19 layers
*   **Slim:** 54 layers

## 3. Problems with "fat" image
*   Contains build-essential (compilers), `apt` cache, and development libraries that are not required for execution;
*   Too large size;
*   Slow image loading and deploying.

## 4. Further Optimization Recommendations
*   Use the `--no-cache-dir` flag during `pip install` to prevent storing temporary installer files.
*   Use torchscript-lite - a lightweight inference-only runtime instead of a full torch, which eliminates unnecessary dependencies and can reduce image size by ~300-400MB
*   Distroless (already used)
