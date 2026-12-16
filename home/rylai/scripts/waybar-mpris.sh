#!/usr/bin/env bash
set -euo pipefail

status=$(playerctl status 2>/dev/null || true)
if [[ "$status" != "Playing" && "$status" != "Paused" ]]; then
    printf '{"text":"","tooltip":"","class":"stopped"}\n'
    exit 0
fi

sep=$'\x1f'
meta=$(playerctl metadata --format "{{playerName}}${sep}{{title}}${sep}{{artist}}${sep}{{album}}${sep}{{position}}${sep}{{mpris:length}}" 2>/dev/null || true)
if [[ -z "$meta" ]]; then
    printf '{"text":"","tooltip":"","class":"stopped"}\n'
    exit 0
fi

IFS="$sep" read -r player title artist album pos_us len_us <<< "$meta"

escape_pango() {
    local s="$1"
    s=${s//&/&amp;}
    s=${s//</&lt;}
    s=${s//>/&gt;}
    printf '%s' "$s"
}

truncate_str() {
    local s="$1" max="$2"
    if (( ${#s} > max )); then
        printf '%s…' "${s:0:max}"
    else
        printf '%s' "$s"
    fi
}

format_time() {
    local secs="$1"
    local h=$(( secs / 3600 ))
    local m=$(( (secs % 3600) / 60 ))
    local s=$(( secs % 60 ))
    if (( h > 0 )); then
        printf '%d:%02d:%02d' "$h" "$m" "$s"
    else
        printf '%d:%02d' "$m" "$s"
    fi
}

case "${player,,}" in
    ytm_rs|ytm-rs) icon="󰗃" ;;
    spotify*)      icon="" ;;
    mpv*)          icon="" ;;
    brave*|chrom*) icon="" ;;
    firefox*)      icon="" ;;
    *)             icon="▶" ;;
esac

short_title=$(escape_pango "$(truncate_str "${title:-Sin título}" 18)")
short_artist=$(escape_pango "$(truncate_str "${artist:-}" 12)")

if [[ -n "$short_artist" ]]; then
    label="${short_title} - ${short_artist}"
else
    label="${short_title}"
fi

if [[ "$status" == "Playing" ]]; then
    css_class="playing"
    bar_text="${icon} ${label}"
    tip_icon="${icon}"
else
    css_class="paused"
    bar_text="⏸ <i>${label}</i>"
    tip_icon="⏸"
fi

full_title=$(escape_pango "${title:-Sin título}")
full_artist=$(escape_pango "${artist:-}")
full_album=$(escape_pango "${album:-}")

subline=""
if [[ -n "$full_artist" && -n "$full_album" ]]; then
    subline="${full_artist}  ·  ${full_album}"
elif [[ -n "$full_artist" ]]; then
    subline="${full_artist}"
elif [[ -n "$full_album" ]]; then
    subline="${full_album}"
fi

progress_line=""
if [[ "${len_us:-}" =~ ^[0-9]+$ && "$len_us" -gt 0 ]]; then
    pos_s=$(( ${pos_us:-0} / 1000000 ))
    len_s=$(( len_us / 1000000 ))
    (( pos_s > len_s )) && pos_s=$len_s

    bar_width=12
    filled=$(( (pos_s * bar_width) / len_s ))
    (( filled >= bar_width )) && filled=$(( bar_width - 1 ))
    empty=$(( bar_width - 1 - filled ))

    bar=""
    for (( i = 0; i < filled; i++ )); do bar+="━"; done
    bar+="●"
    for (( i = 0; i < empty; i++ )); do bar+="─"; done

    progress_line="${bar}  $(format_time "$pos_s") / $(format_time "$len_s")"
fi

tooltip="${tip_icon}  <b>${full_title}</b>"
if [[ -n "$subline" ]]; then
    tooltip+=$'\n'"<small><span alpha='80%'>${subline}</span></small>"
fi
if [[ -n "$progress_line" ]]; then
    tooltip+=$'\n'"<small><span alpha='70%'>${progress_line}</span></small>"
fi

jq -cn \
    --arg text "$bar_text" \
    --arg tooltip "$tooltip" \
    --arg cls "$css_class" \
    '{text: $text, tooltip: $tooltip, class: $cls}'
