# SPDX-FileCopyrightText: 2026 TITAN Capital Forensics LLC
#
# SPDX-License-Identifier: Apache-2.0

FROM gcr.io/oss-fuzz-base/base-builder-python@sha256:febf673cdf02b4bce82d4fcc62e3fefcb3a8699e120f89ed65337a7c47782daa
RUN git clone --depth 1 https://github.com/titan-capital-forensics/titan-statutory-mcp-gate.git $SRC/titan-statutory-mcp-gate
WORKDIR $SRC/titan-statutory-mcp-gate
RUN pip3 install --require-hashes --no-deps --only-binary :all: -r .clusterfuzzlite/requirements-fuzz.txt \
  && groupadd -r fuzz && useradd -r -g fuzz fuzz \
  && mkdir -p "$OUT" "$WORK" \
  && chown -R fuzz:fuzz "$SRC" "$OUT" "$WORK"
COPY --chown=fuzz:fuzz build.sh $SRC/
USER fuzz
