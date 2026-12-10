#!/bin/sh
# Copies kadr's articles into skills/kadr/references/, from the kadr release
# named in Tools/kadr-version. They are kadr's own documentation, compiled
# against that release in kadr's CI, so they are copied rather than rewritten.
#
#   Tools/sync-docs.sh          copy them again
#   Tools/sync-docs.sh --check  fail if a copy differs from the release (CI)
#
# DocC links become plain Markdown on the way: ``Video/export(to:)`` becomes
# `Video.export(to:)`, and <doc:Cookbook> links to the copied file, or to the
# website for an article that isn't copied.
set -eu

root=$(cd "$(dirname "$0")/.." && pwd)
version=$(cat "$root/Tools/kadr-version")
out="$root/skills/kadr/references"
articles="GettingStarted Cookbook KeyframeAnimation MultiTrackComposition Slideshows VideoEffects CustomCompositors Diagnostics FrameAccuracy KnownPlatformIssues"

# kebab GettingStarted -> getting-started
kebab() { echo "$1" | sed -E 's/([a-z])([A-Z])/\1-\2/g' | tr '[:upper:]' '[:lower:]'; }

copy() { # copy NAME DEST
    {
        echo "<!-- Copied from kadr $version, docs/articles/$1.md, by Tools/sync-docs.sh. Change it upstream. -->"
        echo ""
        curl -fsSL "https://raw.githubusercontent.com/SteliyanH/kadr/v$version/docs/articles/$1.md"
    } | ARTICLES="$articles" perl -pe '
        BEGIN { %copied = map { $_ => 1 } split / /, $ENV{ARTICLES} }
        sub kebab { my $s = shift; $s =~ s/([a-z])([A-Z])/$1-$2/g; lc $s }
        s{``([^`]+)``}{
            my $s = $1;
            $s =~ s{-\([^`]*\)$}{};      # thumbnail(at:)-(CMTime)
            $s =~ s{-[a-z0-9]{3,}$}{};   # DocC hash disambiguators
            $s =~ s{/}{.}g;
            "`$s`"
        }ge;
        s{<doc:(\w+)>}{
            $copied{$1} ? "[$1](" . kebab($1) . ".md)"
                        : "[$1](https://steliyanh.github.io/kadr/articles/$1.md)"
        }ge;
    ' > "$2"
}

if [ "${1:-}" = "--check" ]; then
    tmp=$(mktemp -d)
    trap 'rm -rf "$tmp"' EXIT
    status=0
    for name in $articles; do
        file="$(kebab "$name").md"
        copy "$name" "$tmp/$file"
        if ! cmp -s "$tmp/$file" "$out/$file"; then
            echo "references/$file differs from kadr $version. Run Tools/sync-docs.sh." >&2
            status=1
        fi
    done
    exit $status
fi

mkdir -p "$out"
for name in $articles; do
    copy "$name" "$out/$(kebab "$name").md"
    echo "references/$(kebab "$name").md"
done
