#!/bin/bash
set -euo pipefail

echo "$PWD"
mkdir -p binaries
cd binaries && echo "cd binaries"
echo -e "\nWorking with github repo helm/helm\n"
for MAJOR in 3 4 ; do
  echo "Fetching latest release for major version $MAJOR"
  VER=$(
      gh api repos/helm/helm/releases --paginate --jq '.[].tag_name' |
      grep "^v${MAJOR}\." |
      sort -V |
      tail -1
  )
  echo "Downloading latest v${MAJOR} release: ${VER}"
  for FILE in \
    "helm-${VER}-linux-amd64.tar.gz" \
    "helm-${VER}-windows-amd64.zip"
  do
    curl -LSsw "Downloaded $FILE (%{http_code})\n" \
      -O "https://get.helm.sh/${FILE}"
    curl -LSsw "Downloaded $FILE.sha256 (%{http_code})\n" \
      -O "https://get.helm.sh/${FILE}.sha256"
    echo -en "Validating "
    echo "$(cat "$FILE.sha256")  $FILE" | \
    sha256sum -c -
  done
done
cd -