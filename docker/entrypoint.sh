#!/bin/sh
# Render a CV data file into resume.pdf, next to the data file.
set -eu

usage() {
    cat <<'USAGE'
Usage: docker run --rm -v "$PWD:/cv" ghcr.io/avivace/j2-resume DATA [LAYOUT]

  DATA    your CV data, in the mounted folder: a .yaml, .yml or .json file
  LAYOUT  timeline (default), single or plain

Writes resume.pdf next to DATA.
USAGE
}

case "${1:-}" in
    -h|--help) usage; exit 0 ;;
    "") usage >&2; exit 2 ;;
esac

layout=${2:-timeline}
case "$layout" in
    timeline) template=template-timeline.tex; engine=xelatex ;;
    single)   template=template-redinter.tex; engine=xelatex ;;
    plain)    template=template-nonfancy.tex; engine=pdflatex ;;
    *) echo "Unknown layout: $layout (use timeline, single or plain)" >&2; exit 2 ;;
esac

if [ ! -f "$1" ]; then
    echo "No such file: $1 (is its folder mounted at /cv?)" >&2
    exit 2
fi
data=$(realpath "$1")
dir=$(dirname "$data")
build=$(mktemp -d)
trap 'rm -rf "$build"' EXIT

# the templates are read from /opt/j2-resume; TeX finds res.cls there, and a photo next to the data
cd /opt/j2-resume
python3 j2tex.py -i "$data" -t "$template" -o "$build/resume.tex" >/dev/null
cd "$build"
if ! TEXINPUTS="/opt/j2-resume:$dir:" "$engine" -interaction=nonstopmode -halt-on-error resume.tex >/dev/null 2>&1; then
    echo "LaTeX failed; the end of its log:" >&2
    tail -n 25 resume.log >&2
    exit 1
fi

out="$dir/resume.pdf"
cp resume.pdf "$out"
# owned by whoever owns the data file, not by the container's root
chown "$(stat -c %u:%g "$data")" "$out" 2>/dev/null || true
echo "Wrote ${out#/cv/}"
