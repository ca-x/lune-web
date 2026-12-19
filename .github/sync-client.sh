#!/usr/bin/env bash
set -euo pipefail
token=$(curl -fsS 'https://ghcr.io/token?service=ghcr.io&scope=repository:ca-x/lune:pull' | jq -er .token)
status=$(curl -sS -w '%{http_code}' -o client-manifest -H "Authorization: Bearer $token" -H 'Accept: application/vnd.oci.image.manifest.v1+json, application/vnd.docker.distribution.manifest.v2+json' https://ghcr.io/v2/ca-x/lune/manifests/client-downloads)
if [[ $status == 404 ]]; then exit 0; fi
[[ $status == 200 ]]
digest=sha256:$(sha256sum client-manifest | cut -d' ' -f1)
previous=$(gh api --paginate "repos/$GH_REPO/releases" --jq '.[] | select(.draft == false and .prerelease == false) | .tag_name' | grep -E '^client-v[0-9]+\.[0-9]+\.[0-9]+$' | sort -V | tail -1 || true)
if [[ -n $previous ]]; then
  body=$(gh release view "$previous" --json body --jq .body)
  if grep -Fq "$digest" <<< "$body"; then exit 0; fi
fi
image="ghcr.io/ca-x/lune@$digest"
docker pull "$image"
cid=$(docker create "$image" /unused)
trap 'docker rm "$cid" >/dev/null' EXIT
mkdir bundle && cd bundle
docker cp "$cid:/VERSION" .
[[ -s VERSION && ! -L VERSION ]]
tag=$(cat VERSION)
[[ $tag =~ ^client-v[0-9]+\.[0-9]+\.[0-9]+$ ]]
if [[ $tag == "$previous" || $(printf '%s\n%s\n' "$tag" "$previous" | sort -V | tail -1) != "$tag" ]]; then exit 0; fi
files=(LUNE-"${tag#client-v}"-{linux-x86_64.tar.gz,macos-aarch64.tar.gz,windows-x86_64.zip} lune-{android-tv.apk,android.apk,ios-unsigned.zip} latest.json{,.sig} tv-latest.json{,.sig})
for file in SHA256SUMS "${files[@]}"; do
  docker cp "$cid:/$file" .
  [[ -s $file && ! -L $file ]]
done
sha256sum "${files[@]}" | cmp - SHA256SUMS
gh release create "$tag" --latest=false --target "$GITHUB_SHA" --title "月白客户端 · LUNE ${tag#client-v}" --notes "Android & Android TV signed APKs. Desktop archives. macOS ad hoc, iOS unsigned (requires signing). Source archives contain the website only. Bundle $digest" SHA256SUMS "${files[@]}"
echo 'updated=true' >> "$GITHUB_OUTPUT"
