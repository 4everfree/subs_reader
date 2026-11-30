#!/usr/bin/env bash
# Extract one audio track from a video into Ogg Opus for subs_reader.
#
# Output name follows the README rule: <video name>.<lang>.ogg,
# next to the video (or in -o DIR), so it matches <video name>.<lang>.srt.
#
# Usage:
#   extract-audio.sh -l VIDEO...                 list audio tracks
#   extract-audio.sh [opts] TRACK VIDEO...       extract
#
# TRACK:  audio track number, 0-based among audio tracks (0, 1, 2 …)
#         or a language: es / spa, en / eng, ru / rus …
#
# Options:
#   -s SUFFIX   language suffix in the output name (default: from the track's
#               language tag, e.g. spa -> es; "und" if there is no tag)
#   -b BITRATE  Opus bitrate (default 96k)
#   -o DIR      output folder (default: next to the video)
#   -f          overwrite an existing output file
set -euo pipefail

bitrate=96k outdir="" suffix="" force=0 list=0

die() { echo "error: $*" >&2; exit 1; }
usage() { sed -n '2,20p' "$0" | sed 's/^# \{0,1\}//'; exit "${1:-0}"; }

# ISO 639-2 (in video files) <-> ISO 639-1 (in .srt names)
declare -A to2=([eng]=en [spa]=es [rus]=ru [fre]=fr [fra]=fr [ger]=de [deu]=de
  [ita]=it [por]=pt [ukr]=uk [jpn]=ja [kor]=ko [chi]=zh [zho]=zh [pol]=pl
  [tur]=tr [dut]=nl [nld]=nl [cze]=cs [ces]=cs [swe]=sv [fin]=fi [ara]=ar [heb]=he)
declare -A to3=()
for k in "${!to2[@]}"; do [[ -n ${to3[${to2[$k]}]:-} ]] || to3[${to2[$k]}]=$k; done
to3[fr]=fre to3[de]=ger to3[zh]=chi to3[nl]=dut to3[cs]=cze

while getopts "ls:b:o:fh" opt; do
  case $opt in
    l) list=1 ;; s) suffix=$OPTARG ;; b) bitrate=$OPTARG ;;
    o) outdir=$OPTARG ;; f) force=1 ;; h) usage ;; *) usage 1 ;;
  esac
done
shift $((OPTIND - 1))

command -v ffmpeg >/dev/null && command -v ffprobe >/dev/null && command -v jq >/dev/null \
  || die "need ffmpeg, ffprobe and jq"

# Audio tracks as TSV: n  language  codec  channels  title
tracks() {
  ffprobe -v error -select_streams a -show_entries \
    stream=codec_name,channels:stream_tags=language,title -of json "$1" |
  jq -r '.streams | to_entries[] |
    [.key, (.value.tags.language // "und"), .value.codec_name,
     (.value.channels|tostring), (.value.tags.title // "")] | @tsv'
}

if (( list )); then
  (( $# )) || usage 1
  for v in "$@"; do
    echo "== $v"
    tracks "$v" | awk -F'\t' '{printf "  %s  %-4s %-6s %sch  %s\n", $1, $2, $3, $4, $5}'
  done
  exit 0
fi

(( $# >= 2 )) || usage 1
track=$1; shift
[[ -n $outdir ]] && mkdir -p "$outdir"

rc=0
for v in "$@"; do
  [[ -f $v ]] || { echo "skip: no file $v" >&2; rc=1; continue; }
  info=$(tracks "$v")
  [[ -n $info ]] || { echo "skip: no audio tracks in $v" >&2; rc=1; continue; }

  if [[ $track =~ ^[0-9]+$ ]]; then
    line=$(awk -F'\t' -v n="$track" '$1 == n' <<<"$info")
  else
    want=${track,,}; want3=${to3[$want]:-$want}
    line=$(awk -F'\t' -v a="$want" -v b="$want3" '$2 == a || $2 == b' <<<"$info" | head -n1)
  fi
  [[ -n $line ]] || { echo "skip: track '$track' not found in $v; tracks:" >&2
                      sed 's/^/  /' <<<"$info" >&2; rc=1; continue; }

  IFS=$'\t' read -r n lang codec ch title <<<"$line"
  sfx=${suffix:-${to2[$lang]:-$lang}}
  base=$(basename "${v%.*}")
  out="${outdir:-$(dirname "$v")}/$base.$sfx.ogg"

  if [[ -e $out && $force == 0 ]]; then
    echo "skip: $out exists (use -f)" >&2; rc=1; continue
  fi

  echo "$v: track $n ($lang, $codec, ${ch}ch${title:+, $title}) -> $out"
  # Opus via ffmpeg always re-encodes; -ac 2 downmixes 5.1 so the browser plays it reliably
  ffmpeg -hide_banner -loglevel error -stats -y -i "$v" \
    -map "0:a:$n" -vn -sn -dn -map_metadata -1 \
    -ac 2 -c:a libopus -b:a "$bitrate" "$out.part.ogg" \
    && mv -f "$out.part.ogg" "$out" \
    || { rm -f "$out.part.ogg"; echo "failed: $v" >&2; rc=1; continue; }

  # Sanity check: durations should match within 1 s
  dv=$(ffprobe -v error -show_entries format=duration -of csv=p=0 "$v")
  da=$(ffprobe -v error -show_entries format=duration -of csv=p=0 "$out")
  awk -v a="$dv" -v b="$da" 'BEGIN { d = a - b; if (d < 0) d = -d; exit !(d > 1) }' \
    && echo "warning: duration differs: video ${dv}s, audio ${da}s" >&2
done
exit $rc
