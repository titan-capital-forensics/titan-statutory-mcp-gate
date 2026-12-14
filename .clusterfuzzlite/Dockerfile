# SPDX-FileCopyrightText: 2026 TITAN Capital Forensics LLC
#
# SPDX-License-Identifier: Apache-2.0

FROM gcr.io/oss-fuzz-base/base-builder-python@sha256:febf673cdf02b4bce82d4fcc62e3fefcb3a8699e120f89ed65337a7c47782daa
RUN groupadd -r fuzz && useradd -r -g fuzz fuzz \
  && mkdir -p "$SRC/titan-statutory-mcp-gate/.clusterfuzzlite" "$OUT" "$WORK"
COPY --chown=fuzz:fuzz .clusterfuzzlite/requirements-fuzz.txt $SRC/titan-statutory-mcp-gate/.clusterfuzzlite/
WORKDIR $SRC/titan-statutory-mcp-gate
RUN pip3 install --require-hashes --no-deps --only-binary :all: -r .clusterfuzzlite/requirements-fuzz.txt
COPY --chown=fuzz:fuzz src/ $SRC/titan-statutory-mcp-gate/src/
COPY --chown=fuzz:fuzz .clusterfuzzlite/fuzz_gate.py .clusterfuzzlite/build.sh $SRC/titan-statutory-mcp-gate/.clusterfuzzlite/
COPY --chown=fuzz:fuzz .clusterfuzzlite/corpus/ $SRC/titan-statutory-mcp-gate/.clusterfuzzlite/corpus/
COPY --chown=fuzz:fuzz .clusterfuzzlite/build.sh $SRC/
RUN chown -R fuzz:fuzz "$SRC" "$OUT" "$WORK"
USER fuzz
