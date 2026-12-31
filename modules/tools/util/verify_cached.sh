#!/usr/bin/env bash

# Copyright 2026 The cert-manager Authors.
#
# Licensed under the Apache License, Version 2.0 (the "License");
# you may not use this file except in compliance with the License.
# You may obtain a copy of the License at
#
#     http://www.apache.org/licenses/LICENSE-2.0
#
# Unless required by applicable law or agreed to in writing, software
# distributed under the License is distributed on an "AS IS" BASIS,
# WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
# See the License for the specific language governing permissions and
# limitations under the License.

set -o errexit
set -o nounset
set -o pipefail

# Checks a file in the download cache against its reviewed hash. If the file
# does not match, deletes it, downloads it again and checks the new file.

if [[ $# -ne 3 ]]; then
	echo "usage: $0 <make> <path-to-cached-file> <expected-hash>" >&2
	exit 1
fi

make=$1
cached_file=$2
expected_hash=$3

checkhash="$(dirname "${BASH_SOURCE[0]}")/checkhash.sh"

# While hashes are being learned, the expected hash can be wrong. The download
# recipe records the correct one.
if [[ -n "${LEARN_FILE:-}" ]]; then
	exit 0
fi

if "$checkhash" "$cached_file" "$expected_hash" >/dev/null 2>&1; then
	exit 0
fi

echo "[verify] $cached_file does not match its reviewed hash, downloading it again" >&2
rm -f "$cached_file"
"$make" --no-print-directory "$cached_file"

if ! "$checkhash" "$cached_file" "$expected_hash" >&2; then
	echo "[verify] the *_SHA256SUM variable must hold the hash of the stored file, not of the archive it was extracted from" >&2
	exit 1
fi
