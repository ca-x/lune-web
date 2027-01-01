#!/usr/bin/env bash
set -euo pipefail
source_dir=${RUNNER_TEMP:?}/extension-input
snapshot=$RUNNER_TEMP/extension-updates
variants=(standard tv)
slugs=(hls-ad-filter douban-mirror ai-recommend parental-control content-source xiaoya)
market_only=(org.eu.czyt.bilibili org.eu.czyt.rss)
if [[ $1 == pages || ${TAG:-} == extensions-* ]]; then
  slugs+=("${market_only[@]}")
fi

# A missing branch is normal before the first publication. Network failures
# must fail deployment rather than silently removing previously published feeds.
prepare() {
  local remote="https://github.com/$GITHUB_REPOSITORY.git" ref
  ref=$(git ls-remote --heads "$remote" refs/heads/extension-updates)
  git init -q -b extension-updates "$snapshot"
  git -C "$snapshot" remote add origin "$remote"
  if [[ -n $ref ]]; then
    git -C "$snapshot" fetch -q --depth=1 origin refs/heads/extension-updates
    # Keep previous files (including any symlinks) out of the signing workspace.
    git -C "$snapshot" reset -q --mixed FETCH_HEAD
  fi
}

resolve_tag() {
  local sha
  sha=$(gh api "repos/$1/commits/refs/tags/$2" --jq .sha)
  [[ $sha =~ ^[0-9a-f]{40}$ ]] || return 1
  printf '%s' "$sha"
}

fetch_packages() {
  local repo=$1 sha=$2 prefix=$3 variant slug path
  for variant in "${variants[@]}"; do
    mkdir -p "bundled/$variant"
    for slug in "${slugs[@]}"; do
      path="bundled/$variant/$slug.nshpkg"
      # gh filters terminal control sequences even when piping raw binary.
      # Decode GitHub's base64 JSON instead of passing bytecode through it.
      gh api "repos/$repo/contents/$prefix$path?ref=$sha" \
        --jq 'select(.encoding == "base64") | .content' | base64 --decode > "$path"
      test -s "$path"
    done
  done
}

# Every published market build has a permanent, signed, content-addressed feed.
# Read only named blobs, never check out arbitrary files from the data branch.
copy_feed() {
  local dir=$1 slug=$2 file out="dist/updates/extensions/$1"
  mkdir -p "$out"
  for file in latest.json latest.json.sig "$slug.nshpkg"; do
    git -C "$snapshot" cat-file blob "HEAD:$dir/$file" > "$out/$file"
    test -s "$out/$file"
  done
}

manifest() {
  local url=$1 out=$2
  jq --arg id "$id" --arg version "$version" --arg url "$url/latest.json" \
    '{name:$id,id:$id,version:$version,updater:{url:$url,publicKey:.updater.publicKey,packages:{roots:.extensions.roots}}}' \
    nsh.json > entry/nsh.json
  mkdir -p "$out"
  nsh update-manifest --offline --entry entry --package "$pkg" --base-url "$url" --key "$key" --out "$out" >/dev/null 2>&1
  test -s "$out/latest.json.sig"
  jq -e --arg id "$id" --arg url "$url/$slug.nshpkg" --arg hash "$hash" \
    '.id == $id and .package.url == $url and .package.sha256 == $hash and .version == .package.version' \
    "$out/latest.json" >/dev/null
  cp "$pkg" "$out/"
}

case $1 in
  fetch)
    [[ $TAG =~ ^(client|extensions)-v[0-9]+\.[0-9]+\.[0-9]+$ ]]
    # Independent releases cannot supply their own roots, API or updater key.
    host_tag=client-v0.3.10
    if [[ $TAG == client-* ]]; then host_tag=$TAG; fi
    sha=$(resolve_tag ca-x/lune "$host_tag")
    mkdir "$source_dir"
    cd "$source_dir"
    gh api -H 'Accept: application/vnd.github.raw+json' \
      "repos/ca-x/lune/contents/client/nsh.json?ref=$sha" > nsh.json
    jq -e --arg version "${host_tag#client-v}" '.version == $version' nsh.json >/dev/null
    if [[ $TAG == client-* ]]; then
      fetch_packages ca-x/lune "$sha" client/
    fi
    ;;
  fetch-public)
    [[ $TAG =~ ^extensions-v[0-9]+\.[0-9]+\.[0-9]+$ ]]
    cd "$source_dir"
    repo=ca-x/lune-plugins-releases
    sha=$(resolve_tag "$repo" "$TAG")
    fetch_packages "$repo" "$sha" ''
    ;;
  prepare) prepare ;;
  pages)
    prepare
    if ! git -C "$snapshot" rev-parse --verify -q HEAD >/dev/null; then exit 0; fi
    for variant in "${variants[@]}"; do
      for slug in "${slugs[@]}"; do
        dir="$variant/$slug"
        # Snapshots before the first independent source release lack these slots.
        if [[ " ${market_only[*]} " == *" $slug "* ]] && ! git -C "$snapshot" cat-file -e "HEAD:$dir" 2>/dev/null; then
          continue
        fi
        copy_feed "$dir" "$slug"
        if git -C "$snapshot" cat-file -e "HEAD:$dir/by-sha256" 2>/dev/null; then
          hashes=$(git -C "$snapshot" ls-tree -d --name-only "HEAD:$dir/by-sha256")
          for hash in $hashes; do
            [[ $hash =~ ^[a-f0-9]{64}$ ]]
            copy_feed "$dir/by-sha256/$hash" "$slug"
            echo "$hash  dist/updates/extensions/$dir/by-sha256/$hash/$slug.nshpkg" | sha256sum -c -
          done
        fi
      done
    done
    ;;
  sign)
    umask 077
    key="$source_dir/update.secret"
    trap 'rm -f "$key"' EXIT
    printf '%s\n' "${LUNE_UPDATE_KEY:?}" > "$key"
    unset LUNE_UPDATE_KEY
    cd "$source_dir"
    mkdir entry
    touch entry/App.tsx
    jq -e '.id == "org.eu.czyt.lune" and (.extensions.roots | type == "array" and length > 0)' nsh.json >/dev/null
    api=$(jq -er '.extensions.api' nsh.json)
    [[ $api =~ ^[0-9]+\.[0-9]+$ ]]
    roots=()
    count=$(jq '.extensions.roots | length' nsh.json)
    for ((i=0; i<count; i++)); do
      jq -er --argjson i "$i" '.extensions.roots[$i]' nsh.json > "$i.pub"
      roots+=(--root "$i.pub")
    done
    for variant in "${variants[@]}"; do
      host=org.eu.czyt.lune
      if [[ $variant == tv ]]; then host+=.tv; fi
      for slug in "${slugs[@]}"; do
        echo "Checking $variant/$slug"
        id="$host.$slug"
        url="https://ca-x.github.io/lune-web/updates/extensions/$variant/$slug"
        pkg="bundled/$variant/$slug.nshpkg"
        info=$(nsh verify "${roots[@]}" "$pkg" 2>/dev/null)
        prefix="valid: $id (an extension of $host, API $api) "
        [[ $info == "$prefix"* ]]
        version=${info#"$prefix"}
        version=${version%% *}
        # Never use a private entry, script, dependency or build configuration.
        out="$snapshot/$variant/$slug"
        hash=$(sha256sum "$pkg" | cut -d' ' -f1)
        manifest "$url" "$out"
        if git -C "$snapshot" cat-file -e "HEAD:$variant/$slug/latest.json" 2>/dev/null; then
          git -C "$snapshot" cat-file blob "HEAD:$variant/$slug/latest.json" > previous.json
          jq -e --slurpfile old previous.json '
            .package.build > $old[0].package.build or
            (.package.build == $old[0].package.build and .package.sha256 == $old[0].package.sha256)
          ' "$out/latest.json" >/dev/null || { echo 'Changed packages require a higher build'; exit 1; }
        fi
        if [[ $slug != douban-mirror && $slug != ai-recommend ]] &&
            ! git -C "$snapshot" cat-file -e "HEAD:$variant/$slug/by-sha256/$hash" 2>/dev/null; then
          manifest "$url/by-sha256/$hash" "$out/by-sha256/$hash"
        fi
      done
    done
    ;;
  *) exit 2 ;;
esac
