# SPDX-FileCopyrightText: 2026 TITAN Capital Forensics LLC
#
# SPDX-License-Identifier: Apache-2.0

FROM gcr.io/oss-fuzz-base/base-builder-python@sha256:febf673cdf02b4bce82d4fcc62e3fefcb3a8699e120f89ed65337a7c47782daa
COPY . $SRC/titan-statutory-mcp-gate
WORKDIR $SRC/titan-statutory-mcp-gate
RUN pip3 install --require-hashes --no-deps -r .clusterfuzzlite/requirements-fuzz.txt
COPY .clusterfuzzlite/build.sh $SRC/
