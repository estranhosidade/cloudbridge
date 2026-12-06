#!/usr/bin/env bash

# Detect channel Videos-tab URLs so they can be expanded like playlists.
function _youtubesearch_is_channel_videos_url() {
    local value="${1:-}"
    [[ "$value" =~ ^https?://(www\.|m\.)?youtube\.com/(channel/[^/?#]+|@[^/?#]+|c/[^/?#]+|user/[^/?#]+)/videos/?([?#].*)?$ ]]
}

function youtubesearch() {
    #youtubesearch --fast --pt-br --scroll 10000 "https://www.youtube.com/results?search_query=intitle%3ARatinho+intitle%3A(1991|1992|1993|1994|1995|1996|1997|1998|1999|91|92|93|94|95|96|97|98|99)" > 00.tsv
    #youtubesearch --fast --pt-br --scroll 10000 "https://www.youtube.com/results?search_query=intitle%3AFant%C3%A1stico+intitle%3A(1991|1992|1993|1994|1995|1996|1997|1998|1999|91|92|93|94|95|96|97|98|99)" > 01.tsv
    #youtubesearch --fast --pt-br --scroll 10000 "https://www.youtube.com/results?search_query=intitle%3AFant%C3%A1stico+intitle%3A%281991%7C1992%7C1993%7C1994%7C1995%7C1996%7C1997%7C1998%7C1999%7C91%7C92%7C93%7C94%7C95%7C96%7C97%7C98%7C99%29+&sp=EgIYAg%253D%253D" > 02.tsv
    #youtubesearch --fast --pt-br --scroll 10000 "https://www.youtube.com/results?search_query=intitle%3A%22Globo+Reporter%22+intitle%3A%281991%7C1992%7C1993%7C1994%7C1995%7C1996%7C1997%7C1998%7C1999%7C91%7C92%7C93%7C94%7C95%7C96%7C97%7C98%7C99%29+&sp=EgIYAg%253D%253D" > 03.tsv
    #youtubesearch --fast --pt-br --scroll 10000 "https://www.youtube.com/results?search_query=intitle%3AFant%C3%A1stico+intitle%3A%281991%7C1992%7C1993%7C1994%7C1995%7C1996%7C1997%7C1998%7C1999%7C91%7C92%7C93%7C94%7C95%7C96%7C97%7C98%7C99%29+&sp=EgIYAg%253D%253D" > 04.tsv

    local mode="fast"
    local mode_explicit=0
    local type_explicit=0
    local scroll=""
    local type="all"
    local min_duration=""
    local max_duration=""
    local title_filter=""
    local channel_filter=""
    local min_views=""
    local max_views=""
    local after=""
    local order="relevance"
    local pt_br=0
    local verbose=0
    local output_format="tsv"
    local input=""
    local batch_file=""
    local end_options=0

    # ---------------------------------------------------------
    # ARGUMENT PARSING
    # ---------------------------------------------------------

    while (($#)); do

        if ((end_options)); then
            input+="${input:+ }$1"
            shift
            continue
        fi

        case "$1" in
            --)
                end_options=1
                ;;

            --fast)
                mode="fast"
                mode_explicit=1
                ;;

            --full)
                mode="full"
                mode_explicit=1
                ;;

            --json)
                output_format="json"
                ;;

            --tsv)
                output_format="tsv"
                ;;

            --format|--output)
                if [[ -z "${2:-}" ]]; then
                    printf 'Error: %s requires a value.\n' "$1" >&2
                    return 2
                fi

                output_format="${2,,}"
                shift
                ;;

            --batch-file)
                if [[ -z "${2:-}" || ! -f "$2" ]]; then
                    printf 'Error: --batch-file requires an existing URL list file.\n' >&2
                    return 2
                fi
                batch_file="$2"
                shift
                ;;

            --scroll)
                if [[ -z "${2:-}" || ! "$2" =~ ^[0-9]+$ || "$2" -lt 1 ]]; then
                    printf 'Error: --scroll requires a positive number.\n' >&2
                    return 2
                fi

                scroll="$2"
                shift
                ;;

            --type)
                if [[ -z "${2:-}" ]]; then
                    printf 'Error: --type requires a value.\n' >&2
                    return 2
                fi

                type="${2,,}"
                type_explicit=1
                shift
                ;;

            --min-duration)
                min_duration="${2:-}"
                shift
                ;;

            --max-duration)
                max_duration="${2:-}"
                shift
                ;;

            --title)
                title_filter="${2:-}"
                shift
                ;;

            --channel)
                channel_filter="${2:-}"
                shift
                ;;

            --min-views)
                min_views="${2:-}"
                shift
                ;;

            --max-views)
                max_views="${2:-}"
                shift
                ;;

            --after)
                after="${2:-}"
                shift
                ;;

            --order|--sort)
                if [[ -z "${2:-}" ]]; then
                    printf 'Error: %s requires a value.\n' "$1" >&2
                    return 2
                fi

                order="${2,,}"
                shift
                ;;

            --pt|--pt-br)
                pt_br=1
                ;;

            --verbose|-v)
                verbose=1
                ;;

            --help|-h)
                cat <<'HELP'
Usage:
  youtubesearch [OPTIONS] 'SEARCH QUERY'
  youtubesearch [OPTIONS] 'YOUTUBE_SEARCH_URL'
  youtubesearch [OPTIONS] --batch-file URL_LIST_FILE

Search syntax:
  Pass the complete query as one shell-quoted argument. The query itself is
  forwarded unchanged; quotes, | alternatives, parentheses, minus terms,
  and other YouTube search syntax are not interpreted by this script.
  Use -- before a query that begins with a dash.

Extraction:
  --fast                  Flat, faster search-result extraction (default)
  --full                  Extract individual video metadata
                            (automatic for channel /videos URLs unless --fast is explicit)
  --batch-file FILE       Extract URLs listed one per line (internal fallback)
  --scroll N              Maximum number of results

Output:
  --tsv                   Standard TSV output (default)
  --json                  JSON array output
  --format FORMAT         tsv or json

Language:
  --pt                    Brazilian Portuguese
  --pt-br                 Alias for --pt
  --verbose, -v           Verbose yt-dlp output

Filters:
  --type TYPE             all, videos, channels, playlists
  --min-duration TIME     Minimum duration (seconds or H:MM:SS)
  --max-duration TIME     Maximum duration (seconds or H:MM:SS)
  --title TEXT            Only titles containing TEXT
  --channel TEXT          Only channels containing TEXT
  --min-views N           Minimum views (supports K, M, B)
  --max-views N           Maximum views (supports K, M, B)
  --after DATE            Only results on/after DATE
                          Supports YYYYMMDD, YYYY-MM-DD, 7d, 2w, 3mo, 1y

Ordering:
  --order relevance       Preserve YouTube's result order (default)
  --order date            Newest first
  --order newest          Newest first
  --order oldest          Oldest first
  --order views           Highest view count first
  --order title           Alphabetical by title

Standard TSV columns:
  TITLE, ID, LENGTH, VIEWS, AUTHOR, AUTHOR_URL, UPLOAD_DATE,
  DESCRIPTION, URL

JSON fields:
  title, id, length, views, author, author_url, upload_date,
  description, url, duration, duration_string, channel_id, metadata

Date format:
  YYYY-MM-DD       Exact date
  YYYY-MM-DD*      Estimated date

Examples:
  youtubesearch --fast --scroll 1000 '"Globo Repórter" (1991|1992|1993)'
  youtubesearch --fast 'intitle:"program name" intitle:(1991|1992|1993)'
  youtubesearch --fast '"phrase one"|"phrase two" -excluded'
  youtubesearch --pt --min-views 100k 'Chernobyl documentary'
  youtubesearch --json --full 'colorbars lost wave' > videos.json
  youtubesearch -- '-excluded term'
HELP
                return 0
                ;;

            -*)
                printf 'Unknown option: %s\n' "$1" >&2
                printf 'Use --help to see available options.\n' >&2
                return 2
                ;;

            *)
                input+="${input:+ }$1"
                ;;
        esac

        shift
    done

    if [[ -n "$input" && -n "$batch_file" ]]; then
        printf 'Error: provide either a search query/URL or --batch-file, not both.\n' >&2
        return 2
    fi

    if [[ -z "$input" && -z "$batch_file" ]]; then
        printf 'Error: provide a search query, YouTube URL, or --batch-file.\n' >&2
        return 2
    fi

    # A channel's /videos tab is a playlist of video entries. Fully expand
    # each entry by default; --fast remains available for a lightweight scan.
    if [[ -z "$batch_file" ]] && _youtubesearch_is_channel_videos_url "$input"; then
        if ((!mode_explicit)); then
            mode="full"
        fi
        if ((!type_explicit)); then
            type="videos"
        fi
        printf '[youtubesearch] Channel Videos tab detected; extracting as a video playlist (mode=%s).\n' "$mode" >&2
    fi

    # ---------------------------------------------------------
    # VALIDATE OPTIONS
    # ---------------------------------------------------------

    case "$type" in
        all|video|videos|channel|channels|playlist|playlists)
            ;;
        *)
            printf 'Error: invalid --type value: %s\n' "$type" >&2
            return 2
            ;;
    esac

    case "$order" in
        relevance|date|newest|oldest|views|title)
            ;;
        *)
            printf 'Error: invalid --order value: %s\n' "$order" >&2
            return 2
            ;;
    esac

    case "$output_format" in
        json|tsv)
            ;;
        *)
            printf 'Error: invalid output format: %s\n' "$output_format" >&2
            printf 'Supported formats: tsv, json\n' >&2
            return 2
            ;;
    esac

    # ---------------------------------------------------------
    # LOCATE YT-DLP AND ITS PYTHON INTERPRETER
    # ---------------------------------------------------------

    local ytdlp_bin="${YTDLP_BIN:-yt-dlp}"
    local ytdlp_path
    local ytdlp_python=""
    local shebang=""
    local candidate=""
    local interpreter=""
    local shebang_rest=""

    if ! command -v "$ytdlp_bin" >/dev/null 2>&1; then
        printf 'Error: yt-dlp was not found in PATH.\n' >&2
        return 127
    fi

    if ! command -v python3 >/dev/null 2>&1; then
        printf 'Error: python3 was not found in PATH.\n' >&2
        return 127
    fi

    ytdlp_path="$(command -v "$ytdlp_bin")"

    # Prefer the Python interpreter associated with yt-dlp itself.
    if [[ -f "$ytdlp_path" ]]; then

        IFS= read -r shebang < "$ytdlp_path" || true

        if [[ "$shebang" =~ ^#!([^[:space:]]+)([[:space:]]+(.*))?$ ]]; then

            interpreter="${BASH_REMATCH[1]}"
            shebang_rest="${BASH_REMATCH[3]:-}"

            if [[ "${interpreter##*/}" == "env" ]]; then
                shebang_rest="${shebang_rest#-S }"
                candidate="${shebang_rest%% *}"
            else
                candidate="$interpreter"
            fi

            if [[ -n "$candidate" ]]; then

                if [[ -x "$candidate" ]]; then

                    if "$candidate" -c 'import yt_dlp' >/dev/null 2>&1; then
                        ytdlp_python="$candidate"
                    fi

                elif command -v "$candidate" >/dev/null 2>&1; then

                    candidate="$(command -v "$candidate")"

                    if "$candidate" -c 'import yt_dlp' >/dev/null 2>&1; then
                        ytdlp_python="$candidate"
                    fi

                fi
            fi
        fi
    fi

    # Fallback to python3.
    if [[ -z "$ytdlp_python" ]]; then

        if python3 -c 'import yt_dlp' >/dev/null 2>&1; then
            ytdlp_python="$(command -v python3)"
        else
            printf 'Error: yt-dlp Python package is not importable.\n' >&2
            printf 'Install yt-dlp into its Python environment.\n' >&2
            return 127
        fi
    fi

    # Verify required extractor APIs.
    if ! "$ytdlp_python" -c '
from yt_dlp.extractor.youtube._tab import YoutubeTabBaseInfoExtractor
assert hasattr(YoutubeTabBaseInfoExtractor, "_parse_time_text")
assert hasattr(YoutubeTabBaseInfoExtractor, "_extract_video")
' >/dev/null 2>&1; then
        printf 'Error: incompatible yt-dlp YouTube extractor API.\n' >&2
        return 127
    fi

    # ---------------------------------------------------------
    # PREPARE INPUT URL
    # ---------------------------------------------------------

    # Raw search queries are passed as one argument and URL-encoded here.
    # This preserves YouTube search operators and punctuation, including:
    #   intitle:"Jornal Hoje|JN" intitle:(1991|1992|1993|...|99)
    # Do not manually quote or pre-encode the query inside search_query=.
    local target

    if [[ -n "$batch_file" ]]; then
        target=""
    elif [[ "$input" =~ ^https?:// ]]; then
        target="$input"
    else
        target="$(
            python3 -c '
import sys
from urllib.parse import urlencode

query = sys.argv[1]
print("https://www.youtube.com/results?" + urlencode({"search_query": query}))
' "$input"
        )" || return 1
    fi

    # ---------------------------------------------------------
    # BUILD YT-DLP ARGUMENTS
    # ---------------------------------------------------------

    local -a cmd

    cmd=(
        --dump-json
        --simulate
        --no-progress
        --no-warnings
    )

    if ((verbose)); then
        cmd+=(--verbose)
    fi

    # yt-dlp supports "pt", not "pt-BR".
    # Both --pt and --pt-br enable this preference.

    local extractor_args="youtubetab:approximate_date"

    if ((pt_br)); then
        extractor_args="youtube:lang=pt;youtubetab:approximate_date"
    fi

    cmd+=(--extractor-args "$extractor_args")

    if [[ "$mode" == "fast" ]]; then
        cmd+=(
            --flat-playlist
            --lazy-playlist
        )
    else
        cmd+=(--no-flat-playlist)
    fi

    if [[ -n "$scroll" ]]; then
        cmd+=(--playlist-end "$scroll")
    fi

    if [[ -n "$batch_file" ]]; then
        cmd+=(--batch-file "$batch_file")
    else
        cmd+=("$target")
    fi

    # ---------------------------------------------------------
    # YT-DLP DATE EXTRACTION PATCH
    # ---------------------------------------------------------

    local date_patch

    date_patch=$(cat <<'PY'
import sys
import re
import html
import inspect
import unicodedata
import datetime

from yt_dlp.extractor.youtube._tab import YoutubeTabBaseInfoExtractor


DEBUG = "--verbose" in sys.argv or "-v" in sys.argv

# Preserve original methods.
_original_parse = YoutubeTabBaseInfoExtractor._parse_time_text
_original_extract_video = YoutubeTabBaseInfoExtractor._extract_video

_original_extract_lockup = getattr(
    YoutubeTabBaseInfoExtractor,
    "_extract_lockup_view_model",
    None,
)

_parse_supports_report_failure = (
    "report_failure" in inspect.signature(_original_parse).parameters
)


# -------------------------------------------------------------
# NORMALIZE TEXT
# -------------------------------------------------------------

def normalize_text(value):

    value = html.unescape(str(value))
    value = value.replace("\xa0", " ")

    value = unicodedata.normalize("NFKD", value)

    value = "".join(
        char for char in value
        if not unicodedata.combining(char)
    )

    return re.sub(r"\s+", " ", value).strip().casefold()


# -------------------------------------------------------------
# RELATIVE DATE PARSER
#
# Portuguese:
#   há 3 anos
#   há 2 meses
#   há 5 semanas
#   há 4 dias
#   há uma semana
#   3 anos atrás
#   há mais de 6 anos
#
# English:
#   3 years ago
#   2 months ago
#   5 weeks ago
#
# Spanish:
#   hace 3 años
# -------------------------------------------------------------

NUMBER_WORDS = {
    "um": 1,
    "uma": 1,
    "dois": 2,
    "duas": 2,
    "tres": 3,
    "quatro": 4,
    "cinco": 5,
    "seis": 6,
    "sete": 7,
    "oito": 8,
    "nove": 9,
    "dez": 10,
}

UNIT_PATTERN = (
    r"seconds?|secs?|segundos?|seg|s|"
    r"minutes?|mins?|minutos?|min|"
    r"hours?|hrs?|horas?|h|"
    r"days?|dias?|d|"
    r"weeks?|wks?|semanas?|sem|wk|"
    r"months?|mos?|meses?|mes|mo|"
    r"years?|yrs?|anos?|ano|yr|y"
)

DATE_PATTERN = re.compile(
    r"""
    (?<!\w)
    (?:(?:ha|hace)\s+)?
    (?:(?:mais|cerca)\s+de\s+|(?:more\s+than|over)\s+)?
    (?P<number>
        \d+(?:[.,]\d+)?
        |um|uma|dois|duas|tres|quatro|cinco
        |seis|sete|oito|nove|dez
    )
    \s*
    (?P<unit>""" + UNIT_PATTERN + r""")
    (?!\w)
    (?:\s+(?:ago|atras))?
    """,
    re.IGNORECASE | re.VERBOSE,
)


# -------------------------------------------------------------
# DETECT WHETHER A DATE IS AN ESTIMATE
#
# Relative dates and year-only values require estimation.
# Explicit calendar dates do not.
# -------------------------------------------------------------

def is_estimated_date_text(text):

    if not text:
        return False

    text = normalize_text(text)

    # Explicit ISO date: exact.
    if re.search(
        r"(?<!\d)\d{4}-\d{1,2}-\d{1,2}(?!\d)",
        text,
    ):
        return False

    # Explicit DD/MM/YYYY date: exact.
    if re.search(
        r"(?<!\d)\d{1,2}/\d{1,2}/(?:19\d{2}|20\d{2})(?!\d)",
        text,
    ):
        return False

    # Year-only values are represented as January 1,
    # so they must be marked as estimated.
    if re.fullmatch(r"(19\d{2}|20\d{2})", text):
        return True

    # Relative dates are estimates.
    if re.search(
        r"\b(today|now|hoje|agora|yesterday|ontem)\b",
        text,
    ):
        return True

    return DATE_PATTERN.search(text) is not None


def subtract_months(value, amount):

    month_index = value.month - 1 - amount

    year = value.year + month_index // 12
    month = month_index % 12 + 1

    import calendar

    day = min(
        value.day,
        calendar.monthrange(year, month)[1],
    )

    return value.replace(
        year=year,
        month=month,
        day=day,
    )


def parse_relative_timestamp(text):

    if not text:
        return None

    text = normalize_text(text)

    now = datetime.datetime.now(datetime.timezone.utc)

    # Today / now.
    if re.search(r"\b(today|now|hoje|agora)\b", text):
        return int(now.timestamp())

    # Yesterday.
    if re.search(r"\b(yesterday|ontem)\b", text):
        return int(
            (now - datetime.timedelta(days=1)).timestamp()
        )

    # Year-only publication text: treat as January 1.
    year_match = re.fullmatch(
        r"(19\d{2}|20\d{2})",
        text,
    )

    if year_match:

        year = int(year_match.group(1))

        return int(
            datetime.datetime(
                year,
                1,
                1,
                tzinfo=datetime.timezone.utc,
            ).timestamp()
        )

    # Absolute numeric dates.
    absolute = re.search(
        r"(?<!\d)(\d{4})-(\d{1,2})-(\d{1,2})(?!\d)",
        text,
    )

    if absolute:

        try:
            date_value = datetime.datetime(
                int(absolute.group(1)),
                int(absolute.group(2)),
                int(absolute.group(3)),
                tzinfo=datetime.timezone.utc,
            )
            return int(date_value.timestamp())

        except ValueError:
            pass

    absolute = re.search(
        r"(?<!\d)(\d{1,2})/(\d{1,2})/(19\d{2}|20\d{2})(?!\d)",
        text,
    )

    if absolute:

        try:
            date_value = datetime.datetime(
                int(absolute.group(3)),
                int(absolute.group(2)),
                int(absolute.group(1)),
                tzinfo=datetime.timezone.utc,
            )
            return int(date_value.timestamp())

        except ValueError:
            pass

    # Relative time.
    match = DATE_PATTERN.search(text)

    if not match:
        return None

    number_text = match.group("number")
    unit = match.group("unit")

    if number_text in NUMBER_WORDS:
        amount = float(NUMBER_WORDS[number_text])
    else:
        try:
            amount = float(number_text.replace(",", "."))
        except ValueError:
            return None

    unit = unit.lower()

    if unit.startswith(("second", "sec", "seg")) or unit == "s":
        seconds = amount

    elif unit.startswith(("minute", "min")):
        seconds = amount * 60

    elif unit.startswith(("hour", "hr", "hora")) or unit == "h":
        seconds = amount * 3600

    elif unit.startswith(("day", "dia")) or unit == "d":
        seconds = amount * 86400

    elif unit.startswith(("week", "wk", "sem")):
        seconds = amount * 7 * 86400

    elif unit.startswith(("month", "mo", "mes")):
        seconds = amount * 30.436875 * 86400

    elif unit.startswith(("year", "yr", "ano")) or unit == "y":
        seconds = amount * 365.2425 * 86400

    else:
        return None

    try:

        result = now - datetime.timedelta(seconds=seconds)

        return int(result.timestamp())

    except (ValueError, OverflowError, OSError):
        return None


# -------------------------------------------------------------
# TRACK ESTIMATED DATES PARSED BY YT-DLP
#
# This is important because yt-dlp itself can populate the
# timestamp before our fallback extraction runs.
# -------------------------------------------------------------

def mark_parsed_estimated_date(self, entry):

    if not isinstance(entry, dict):
        return

    timestamp = entry.get("timestamp")

    if timestamp is None:
        return

    try:

        estimated_timestamps = getattr(
            self,
            "_youtubesearch_approximate_timestamps",
            set(),
        )

        if int(float(timestamp)) in estimated_timestamps:
            entry["_upload_date_estimated"] = True

    except (ValueError, TypeError, OverflowError):
        pass


# -------------------------------------------------------------
# PATCH THE ACTUAL YT-DLP DATE PARSER
#
# IMPORTANT: patch YoutubeTabBaseInfoExtractor directly.
# Its inherited method is what the search extractor invokes.
# -------------------------------------------------------------

def patched_parse_time_text(
    self,
    text,
    report_failure=True,
):

    timestamp = parse_relative_timestamp(text)

    if timestamp is not None:

        # Track only genuinely estimated dates.
        if is_estimated_date_text(text):

            estimated_timestamps = getattr(
                self,
                "_youtubesearch_approximate_timestamps",
                None,
            )

            if estimated_timestamps is not None:
                estimated_timestamps.add(int(timestamp))

        if DEBUG:
            print(
                f"[DATE PARSED] {text!r} -> {timestamp}",
                file=sys.stderr,
            )

        return timestamp

    # Preserve yt-dlp's original handling of other date formats.
    try:

        if _parse_supports_report_failure:

            return _original_parse(
                self,
                text,
                report_failure=report_failure,
            )

        return _original_parse(self, text)

    except Exception as exc:

        if DEBUG:
            print(
                f"[DATE PARSE ERROR] {text!r}: {exc!r}",
                file=sys.stderr,
            )

        return None


YoutubeTabBaseInfoExtractor._parse_time_text = (
    patched_parse_time_text
)


# -------------------------------------------------------------
# RECURSIVELY READ TEXT FROM YOUTUBE RENDERER OBJECTS
# -------------------------------------------------------------

def collect_strings(value, depth=0):

    if depth > 10:
        return

    if isinstance(value, str):

        if value:
            yield value

        return

    if isinstance(value, list):

        for item in value:
            yield from collect_strings(item, depth + 1)

        return

    if isinstance(value, dict):

        for item in value.values():
            yield from collect_strings(item, depth + 1)


# -------------------------------------------------------------
# ATTACH APPROXIMATE DATE TO EXTRACTED ENTRY
# -------------------------------------------------------------

def attach_date(entry, candidates, source):

    if not isinstance(entry, dict):
        return False

    if entry.get("timestamp") is not None:
        return True

    candidates = list(dict.fromkeys(candidates))

    for candidate in candidates:

        timestamp = parse_relative_timestamp(candidate)

        if timestamp is None:
            continue

        entry["timestamp"] = timestamp

        date_value = datetime.datetime.fromtimestamp(
            timestamp,
            datetime.timezone.utc,
        )

        entry["upload_date"] = date_value.strftime("%Y%m%d")

        # Preserve whether the date was estimated.
        entry["_upload_date_estimated"] = (
            is_estimated_date_text(candidate)
        )

        if DEBUG:
            print(
                f"[DATE FOUND] "
                f"ID={entry.get('id', '')} "
                f"SOURCE={source} "
                f"TEXT={candidate!r} "
                f"DATE={entry['upload_date']} "
                f"ESTIMATED={entry['_upload_date_estimated']}",
                file=sys.stderr,
            )

        return True

    if DEBUG:

        print(
            f"[DATE MISSING] "
            f"ID={entry.get('id', '')} "
            f"SOURCE={source} "
            f"CANDIDATES={candidates!r}",
            file=sys.stderr,
        )

    return False


# -------------------------------------------------------------
# LEGACY YOUTUBE VIDEO RENDERER
#
# Invidious source:
# publishedTimeText.simpleText
#
# Also supports videoInfo containing views + publication time.
# -------------------------------------------------------------

def patched_extract_video(self, renderer):

    # Reset date tracking for this video.
    self._youtubesearch_approximate_timestamps = set()

    entry = _original_extract_video(
        self,
        renderer,
    )

    if not isinstance(entry, dict):
        return entry

    # Detect approximate timestamps already parsed by yt-dlp.
    mark_parsed_estimated_date(self, entry)

    candidates = []

    for key in (
        "publishedTimeText",
        "videoInfo",
        "timestampText",
    ):

        candidates.extend(
            collect_strings(renderer.get(key))
        )

    # Shorts sometimes expose a separate timestamp.
    reel_header = (
        renderer.get("navigationEndpoint", {})
        .get("reelWatchEndpoint", {})
        .get("overlay", {})
        .get("reelPlayerOverlayRenderer", {})
        .get("reelPlayerHeaderSupportedRenderers", {})
        .get("reelPlayerHeaderRenderer", {})
    )

    candidates.extend(
        collect_strings(
            reel_header.get("timestampText")
        )
    )

    attach_date(
        entry,
        candidates,
        "videoRenderer",
    )

    return entry


YoutubeTabBaseInfoExtractor._extract_video = (
    patched_extract_video
)


# -------------------------------------------------------------
# MODERN YOUTUBE LOCKUP VIEW MODEL
#
# NewPipe-style extraction:
# metadataRows -> metadataParts -> text
#
# Do not assume only the final metadata part contains the date.
# -------------------------------------------------------------

if _original_extract_lockup is not None:

    def patched_extract_lockup(self, view_model):

        # Reset date tracking for this video.
        self._youtubesearch_approximate_timestamps = set()

        entry = _original_extract_lockup(
            self,
            view_model,
        )

        if not isinstance(entry, dict):
            return entry

        # Detect approximate timestamps already parsed by yt-dlp.
        mark_parsed_estimated_date(self, entry)

        if entry.get("timestamp") is not None:
            return entry

        candidates = []

        metadata = view_model.get("metadata") or {}

        lockup_metadata = (
            metadata.get("lockupMetadataViewModel") or {}
        )

        content_metadata = (
            lockup_metadata.get("metadata") or {}
        ).get("contentMetadataViewModel") or {}

        # Scan EVERY metadata row and EVERY metadata part.
        rows = content_metadata.get("metadataRows") or []

        for row in rows:

            if not isinstance(row, dict):
                continue

            parts = row.get("metadataParts") or []

            for part in parts:

                if not isinstance(part, dict):
                    continue

                candidates.extend(
                    collect_strings(part.get("text"))
                )

                candidates.extend(
                    collect_strings(part.get("accessibilityLabel"))
                )

                candidates.extend(
                    collect_strings(part.get("accessibilityData"))
                )

        # Additional possible date locations.
        candidates.extend(
            collect_strings(
                view_model.get("publishedTimeText")
            )
        )

        candidates.extend(
            collect_strings(
                view_model.get("timestampText")
            )
        )

        attach_date(
            entry,
            candidates,
            "lockup-metadataRows",
        )

        return entry

    YoutubeTabBaseInfoExtractor._extract_lockup_view_model = (
        patched_extract_lockup
    )


# -------------------------------------------------------------
# RUN NORMAL YT-DLP CLI WITH THE PATCHED EXTRACTORS
# -------------------------------------------------------------

import yt_dlp

yt_args = sys.argv[1:]

sys.argv = [
    "yt-dlp",
    *yt_args,
]

raise SystemExit(yt_dlp.main())

PY
) || return 1

    # ---------------------------------------------------------
    # PYTHON JSON -> GENERIC TSV / JSON PROCESSOR
    # ---------------------------------------------------------

    local processor

    processor=$(cat <<'PY'
import sys
import re
import json
import datetime

(
    type_filter,
    min_duration,
    max_duration,
    title_filter,
    channel_filter,
    min_views,
    max_views,
    after_filter,
    order,
    output_format,
) = sys.argv[1:]


# -------------------------------------------------------------
# CLEANING AND TSV OUTPUT
# -------------------------------------------------------------

def clean(value):

    # Missing values are empty strings, never NA.
    if value is None:
        return ""

    value = str(value)

    # Prevent embedded tabs/newlines from breaking TSV columns.
    return re.sub(r"\s+", " ", value).strip()


def write_tsv(row):

    sys.stdout.write(
        "\t".join(clean(value) for value in row) + "\n"
    )


# -------------------------------------------------------------
# FIRST NON-EMPTY VALUE
# -------------------------------------------------------------

def first(data, *keys):

    for key in keys:

        value = data.get(key)

        if value is not None and value != "":
            return value

    return None


# -------------------------------------------------------------
# NUMBER PARSING
# -------------------------------------------------------------

def parse_number(value):

    if value is None:
        return None

    if isinstance(value, (int, float)):
        return int(value)

    text = str(value).strip().lower()

    text = text.replace(",", "").replace(" ", "")

    match = re.fullmatch(
        r"(\d+(?:\.\d+)?)([kmb]?)",
        text,
    )

    if not match:
        return None

    number = float(match.group(1))
    suffix = match.group(2)

    multipliers = {
        "": 1,
        "k": 1_000,
        "m": 1_000_000,
        "b": 1_000_000_000,
    }

    return int(number * multipliers[suffix])


# -------------------------------------------------------------
# DURATION PARSING
# -------------------------------------------------------------

def parse_duration(value):

    if value is None:
        return None

    if isinstance(value, (int, float)):
        return int(value)

    text = str(value).strip().lower()

    if not text:
        return None

    if text.isdigit():
        return int(text)

    if re.fullmatch(r"\d+(?::\d+){1,2}", text):

        try:
            parts = [
                int(part)
                for part in text.split(":")
            ]

            if len(parts) == 2:
                return parts[0] * 60 + parts[1]

            return (
                parts[0] * 3600
                + parts[1] * 60
                + parts[2]
            )

        except ValueError:
            return None

    matches = re.findall(
        r"(\d+(?:\.\d+)?)\s*(hours?|hrs?|h|minutes?|mins?|m|seconds?|secs?|s)",
        text,
    )

    if not matches:
        return None

    total = 0

    for number, unit in matches:

        number = float(number)
        unit = unit.lower()

        if unit.startswith("h"):
            total += number * 3600

        elif unit.startswith("m"):
            total += number * 60

        else:
            total += number

    return int(total)


# -------------------------------------------------------------
# DATE PARSING
# -------------------------------------------------------------

def parse_date(value):

    if not value:
        return None

    text = str(value).strip().lower()

    relative = re.fullmatch(
        r"(\d+)\s*(d|day|days|w|week|weeks|mo|month|months|y|year|years)",
        text,
    )

    if relative:

        amount = int(relative.group(1))
        unit = relative.group(2)

        if unit in ("d", "day", "days"):
            delta = datetime.timedelta(days=amount)

        elif unit in ("w", "week", "weeks"):
            delta = datetime.timedelta(weeks=amount)

        elif unit in ("mo", "month", "months"):
            delta = datetime.timedelta(days=amount * 30.436875)

        else:
            delta = datetime.timedelta(days=amount * 365.2425)

        return (
            datetime.datetime.now(datetime.timezone.utc).date()
            - delta
        )

    # Year-only values.
    if re.fullmatch(r"(19\d{2}|20\d{2})", text):

        try:
            return datetime.date(int(text), 1, 1)

        except ValueError:
            return None

    for fmt in (
        "%Y%m%d",
        "%Y-%m-%d",
        "%Y/%m/%d",
        "%Y-%m",
    ):

        try:
            return datetime.datetime.strptime(
                text,
                fmt,
            ).date()

        except ValueError:
            pass

    return None


# -------------------------------------------------------------
# GET UPLOAD DATE
# -------------------------------------------------------------

def get_upload_date(data):

    # Exact dates first.
    raw = first(
        data,
        "upload_date",
        "release_date",
    )

    if raw:

        parsed = parse_date(raw)

        if parsed:
            return parsed

    # Approximate timestamps recovered from localized text.
    timestamp = first(
        data,
        "timestamp",
        "release_timestamp",
    )

    if timestamp is not None:

        try:
            return datetime.datetime.fromtimestamp(
                float(timestamp),
                datetime.timezone.utc,
            ).date()

        except (
            ValueError,
            TypeError,
            OverflowError,
            OSError,
        ):
            pass

    # Last resort: year-only information.
    release_year = first(
        data,
        "release_year",
    )

    if release_year is not None:

        try:

            year = int(release_year)

            if 1000 <= year <= 9999:
                return datetime.date(year, 1, 1)

        except (ValueError, TypeError):
            pass

    return None


# -------------------------------------------------------------
# DATE FORMATTING
#
# Exact:     YYYY-MM-DD
# Estimated: YYYY-MM-DD*
# -------------------------------------------------------------

def format_date(value, estimated=False):

    if value is None:
        return ""

    result = value.strftime("%Y-%m-%d")

    if estimated:
        result += "*"

    return result


# -------------------------------------------------------------
# DURATION FORMATTING
# -------------------------------------------------------------

def format_duration(data):

    raw = first(
        data,
        "duration_string",
    )

    if raw:
        return clean(raw)

    seconds = parse_duration(
        first(data, "duration")
    )

    if seconds is None:
        return ""

    hours, remainder = divmod(seconds, 3600)

    minutes, seconds = divmod(remainder, 60)

    if hours:
        return f"{hours}:{minutes:02d}:{seconds:02d}"

    return f"{minutes}:{seconds:02d}"


# -------------------------------------------------------------
# RESULT CLASSIFICATION
# -------------------------------------------------------------

def classify_result(data):

    url = str(
        first(
            data,
            "webpage_url",
            "original_url",
            "url",
        ) or ""
    ).lower()

    if "/shorts/" in url or "watch?v=" in url:
        return "video"

    if "/playlist" in url or "list=" in url:
        return "playlist"

    if (
        "/channel/" in url
        or "/@" in url
        or "/c/" in url
        or "/user/" in url
    ):
        return "channel"

    if first(
        data,
        "duration",
        "duration_string",
    ) is not None:
        return "video"

    # yt-dlp's flat YouTube-tab entries may be {_type: "url", id: ...}
    # with url containing only the video ID and no duration or watch URL.
    # YouTube video IDs are 11 URL-safe characters; channel and playlist IDs
    # use different lengths, so this safely recognizes those video stubs.
    video_id = first(data, "id", "display_id")
    if video_id and re.fullmatch(r"[A-Za-z0-9_-]{11}", str(video_id)):
        return "video"

    return "unknown"


# -------------------------------------------------------------
# TYPE FILTER
# -------------------------------------------------------------

def matches_type(data):

    wanted = type_filter.lower()

    if wanted in ("all", ""):
        return True

    aliases = {
        "videos": "video",
        "video": "video",
        "channels": "channel",
        "channel": "channel",
        "playlists": "playlist",
        "playlist": "playlist",
    }

    return classify_result(data) == aliases.get(
        wanted,
        wanted,
    )


# -------------------------------------------------------------
# FILTER MATCHING
# -------------------------------------------------------------

def matches_filters(data):

    title = str(
        first(data, "title", "fulltitle") or ""
    )

    author = str(
        first(data, "uploader", "channel", "creator") or ""
    )

    if (
        title_filter
        and title_filter.casefold() not in title.casefold()
    ):
        return False

    if (
        channel_filter
        and channel_filter.casefold() not in author.casefold()
    ):
        return False

    duration = parse_duration(
        first(data, "duration", "duration_string")
    )

    if min_duration:

        minimum = parse_duration(min_duration)

        if minimum is not None:

            if duration is None or duration < minimum:
                return False

    if max_duration:

        maximum = parse_duration(max_duration)

        if maximum is not None:

            if duration is None or duration > maximum:
                return False

    views = parse_number(
        first(
            data,
            "view_count",
            "concurrent_view_count",
            "view_count_text",
        )
    )

    if min_views:

        minimum = parse_number(min_views)

        if minimum is not None:

            if views is None or views < minimum:
                return False

    if max_views:

        maximum = parse_number(max_views)

        if maximum is not None:

            if views is None or views > maximum:
                return False

    if after_filter:

        minimum_date = parse_date(after_filter)
        upload_date = get_upload_date(data)

        if minimum_date:

            if upload_date is None or upload_date < minimum_date:
                return False

    return True


# -------------------------------------------------------------
# NORMALIZE VIDEO PAGE URL
#
# Flat playlist entries can expose url as a bare 11-character video ID.
# Convert those IDs into watch URLs instead of leaking them into TSV/JSON.
# -------------------------------------------------------------

def make_video_url(data, video_id):
    url = first(data, "webpage_url", "original_url", "url")

    if url is not None:
        url = str(url).strip()

        if re.fullmatch(r"[A-Za-z0-9_-]{11}", url):
            url = ""
        elif not re.match(r"^https?://", url, re.IGNORECASE):
            url = ""

    if not url and video_id:
        url = f"https://www.youtube.com/watch?v={video_id}"

    return url or ""


# -------------------------------------------------------------
# BUILD STANDARD TSV OUTPUT ROW
# -------------------------------------------------------------

def make_row(data):

    title = first(
        data,
        "title",
        "fulltitle",
    )

    video_id = first(
        data,
        "id",
        "display_id",
    )

    length = format_duration(data)

    views = first(
        data,
        "view_count",
        "concurrent_view_count",
        "view_count_text",
    )

    author = first(
        data,
        "uploader",
        "channel",
        "creator",
    )

    author_url = first(
        data,
        "channel_url",
        "uploader_url",
    )

    upload_date = format_date(
        get_upload_date(data),
        estimated=bool(data.get("_upload_date_estimated")),
    )

    # Preserve original description (with newlines) inside a JSON object.
    # This is the form required for youtubesearch TSV output.
    raw_description = first(
        data,
        "description",
        "description_snippet",
        "descriptionSnippet",
    )

    if raw_description is None:
        description = ""
    else:
        description = json.dumps(
            {"description": raw_description},
            ensure_ascii=False,
        )

    url = make_video_url(data, video_id)

    return [
        title,
        video_id,
        length,
        views,
        author,
        author_url,
        upload_date,
        description,
        url,
    ]


# -------------------------------------------------------------
# BUILD JSON OBJECT
#
# Descriptions are NOT cleaned or flattened.
# Unicode, quotation marks, backslashes, tabs and line breaks
# are preserved and correctly escaped by json.dump().
# -------------------------------------------------------------

def make_json_object(data):

    title = first(
        data,
        "title",
        "fulltitle",
    )

    video_id = first(
        data,
        "id",
        "display_id",
    )

    views = first(
        data,
        "view_count",
        "concurrent_view_count",
        "view_count_text",
    )

    author = first(
        data,
        "uploader",
        "channel",
        "creator",
    )

    author_url = first(
        data,
        "channel_url",
        "uploader_url",
    )

    upload_date = format_date(
        get_upload_date(data),
        estimated=bool(data.get("_upload_date_estimated")),
    )

    # Preserve the original extracted description.
    description = first(
        data,
        "description",
        "description_snippet",
        "descriptionSnippet",
    )

    url = make_video_url(data, video_id)

    # Normalized generic fields plus raw yt-dlp metadata. The raw record
    # keeps extractor fields available to downstream adapters without
    # teaching youtubesearch about their output schemas.
    return {
        "title": title,
        "id": video_id,
        "length": format_duration(data),
        "views": views,
        "author": author,
        "author_url": author_url,
        "upload_date": upload_date,
        "description": description,
        "url": url,
        "duration": parse_duration(first(data, "duration", "duration_string")),
        "duration_string": format_duration(data),
        "channel_id": first(data, "channel_id", "uploader_id"),
        "metadata": data,
    }


# -------------------------------------------------------------
# SORTING
#
# Always sort using the original YouTube metadata, independent
# of the output representation selected by the caller.
# -------------------------------------------------------------

def sort_key(item):

    data, result = item

    if order in ("date", "newest"):

        date_value = get_upload_date(data)

        return date_value or datetime.date.min

    if order == "oldest":

        date_value = get_upload_date(data)

        return date_value or datetime.date.max

    if order == "views":

        views = parse_number(
            first(
                data,
                "view_count",
                "concurrent_view_count",
                "view_count_text",
            )
        )

        return views if views is not None else -1

    if order == "title":

        title = first(
            data,
            "title",
            "fulltitle",
        )

        return clean(title).casefold()

    return 0


# -------------------------------------------------------------
# OUTPUT HEADERS
# -------------------------------------------------------------

if output_format == "tsv":

    write_tsv([
        "TITLE",
        "ID",
        "LENGTH",
        "VIEWS",
        "AUTHOR",
        "AUTHOR_URL",
        "UPLOAD_DATE",
        "DESCRIPTION",
        "URL",
    ])

    sys.stdout.flush()



# -------------------------------------------------------------
# PROCESS JSON LINES
# -------------------------------------------------------------

buffered = order != "relevance"

collected = []
json_results = []

for line in sys.stdin:

    line = line.strip()

    if not line:
        continue

    try:
        data = json.loads(line)

    except json.JSONDecodeError:
        continue

    if not isinstance(data, dict):
        continue

    if not matches_type(data):
        continue

    if not matches_filters(data):
        continue

    if output_format == "json":

        obj = make_json_object(data)

        if buffered:
            collected.append((data, obj))
        else:
            json_results.append(obj)

    else:

        row = make_row(data)

        if buffered:
            collected.append((data, row))
        else:
            write_tsv(row)
            sys.stdout.flush()


# -------------------------------------------------------------
# SORTING
# -------------------------------------------------------------

if buffered:

    reverse = order in (
        "date",
        "newest",
        "views",
    )

    collected.sort(
        key=sort_key,
        reverse=reverse,
    )


# -------------------------------------------------------------
# JSON OUTPUT
# -------------------------------------------------------------

if output_format == "json":

    if buffered:

        json_results = [
            result
            for data, result in collected
        ]

    json.dump(
        json_results,
        sys.stdout,
        ensure_ascii=False,
        indent=2,
    )

    sys.stdout.write("\n")
    sys.stdout.flush()


# -------------------------------------------------------------
# SORTED TSV OUTPUT
# -------------------------------------------------------------

elif buffered:

    for data, row in collected:
        write_tsv(row)

    sys.stdout.flush()

PY
) || return 1

    # ---------------------------------------------------------
    # RUN PATCHED YT-DLP -> GENERIC TSV / JSON
    # ---------------------------------------------------------

    local old_pipefail

    old_pipefail="$(
        set -o | awk '$1 == "pipefail" {print $2}'
    )"

    set -o pipefail

    local result_status=0

    if "$ytdlp_python" -c "$date_patch" "${cmd[@]}" |
        python3 -c "$processor" \
            "$type" \
            "$min_duration" \
            "$max_duration" \
            "$title_filter" \
            "$channel_filter" \
            "$min_views" \
            "$max_views" \
            "$after" \
            "$order" \
            "$output_format"
    then
        result_status=0
    else
        result_status=$?
    fi

    if [[ "$old_pipefail" != "on" ]]; then
        set +o pipefail
    fi

    return "$result_status"
}


# =====================================================================
# TV90 INPUT-LIST ENRICHMENT
#
# Integrated into the Bash library. Actual YouTube extraction is delegated
# to youtubesearch(), so this mode shares its yt-dlp configuration, date
# patch, channel-video handling, JSON fields and error behavior.
# =====================================================================
function _listadeprogramasyt_enrich_file() {
    local input_file="$1"; shift
    local output="$1"; shift
    local mode="$1"; shift
    local mode_explicit="$1"; shift
    local scroll="$1"; shift
    local pt_br="$1"; shift
    local verbose="$1"; shift
    local title_filter="$1"; shift
    local channel_filter="$1"; shift
    local min_duration="$1"; shift
    local max_duration="$1"; shift
    local min_views="$1"; shift
    local max_views="$1"; shift
    local after_filter="$1"; shift
    local order="$1"; shift

    local python_bin="python3"
    local tmp_root="${TMPDIR:-/tmp}"
    local work_dir sources_json jobs_file results_manifest errors_file output_tmp
    local index encoded_url url result_file effective_mode="$mode"

    [[ -f "$input_file" ]] || { printf 'Error: input file not found: %s\n' "$input_file" >&2; return 2; }
    if [[ -z "$output" ]]; then
        local input_stem="${input_file%.*}"
        [[ "$input_stem" != "$input_file" ]] || input_stem="$input_file"
        output="${input_stem}_enriquecida.tsv"
    fi
    [[ "$input_file" != "$output" ]] || { printf 'Error: input and output paths must be different.\n' >&2; return 2; }

    # Full extraction is the default for TV90 enrichment. Explicit --fast
    # remains available, but metadata-based filters/sorting need full fields.
    if ((!mode_explicit)); then effective_mode="full"; fi
    if [[ -n "$title_filter" || -n "$channel_filter" || -n "$min_duration" ||
          -n "$max_duration" || -n "$min_views" || -n "$max_views" ||
          -n "$after_filter" || "$order" != "relevance" ]]; then
        effective_mode="full"
    fi

    work_dir="$(mktemp -d "$tmp_root/listadeprogramasyt-tv90.XXXXXX")" || return 1
    sources_json="$work_dir/sources.json"
    jobs_file="$work_dir/jobs.tsv"
    results_manifest="$work_dir/results.txt"
    errors_file="$work_dir/errors.txt"
    mkdir -p -- "$(dirname -- "$output")" || { rm -rf -- "$work_dir"; return 1; }
    output_tmp="$(mktemp "$output.tmp.XXXXXX")" || { rm -rf -- "$work_dir"; return 1; }

    # Input may be a TV90 TSV with URL/Link column, a headerless URL list,
    # or plain text with one URL per line. All original columns are retained.
    if ! "$python_bin" - "$input_file" "$sources_json" "$jobs_file" <<'PYINPUT'
import base64, csv, io, json, re, sys
from urllib.parse import parse_qs, urlparse

path, sources_path, jobs_path = sys.argv[1:4]
url_headers = {
    "url", "urls", "link", "links", "video_url", "playlist_url", "youtube_url",
    "video", "playlist", "address", "endereco", "url_video",
}
def norm(value):
    return re.sub(r"[^a-z0-9]+", "_", str(value or "").strip().lower()).strip("_")
def find_url(cells):
    return next((cell.strip() for cell in cells if cell.strip().startswith(("http://", "https://"))), "")

raw = open(path, "rb").read()
try:
    decoded = raw.decode("utf-8-sig")
except UnicodeDecodeError:
    decoded = raw.decode("cp1252")
rows = list(csv.reader(io.StringIO(decoded, newline=""), delimiter="\t"))
if not rows:
    raise SystemExit("Input file is empty.")

first = [cell.strip() for cell in rows[0]]
url_header = next((cell for cell in first if norm(cell) in url_headers), None)
items = []

if url_header:
    headers = first
    url_index = headers.index(url_header)
    for line_number, cells in enumerate(rows[1:], 2):
        if not any(cell.strip() for cell in cells):
            continue
        source = {norm(header): cells[i] for i, header in enumerate(headers) if i < len(cells)}
        url = cells[url_index].strip() if url_index < len(cells) else ""
        url = url or find_url(cells)
        if url:
            items.append({"url": url, "source": source})
        else:
            print(f"[SKIP] Row {line_number} has no URL.", file=sys.stderr)
else:
    for line_number, cells in enumerate(rows, 1):
        if not any(cell.strip() for cell in cells):
            continue
        url = find_url(cells)
        if not url:
            print(f"[SKIP] Row {line_number} has no HTTP(S) URL.", file=sys.stderr)
            continue
        source = {}
        url_index = cells.index(url)
        # Preserve the observed ID, URL, yes/no, playlist-name layout.
        if url_index == 1 and len(cells) >= 4:
            try:
                supplied_id = cells[0].strip()
                actual_id = parse_qs(urlparse(url).query).get("v", [""])[0]
            except Exception:
                supplied_id = actual_id = ""
            if supplied_id and supplied_id == actual_id and cells[2].strip().lower() in {
                "yes", "no", "true", "false", "1", "0"
            }:
                source = {"id": supplied_id, "is_original_entry": cells[2].strip()}
                if cells[3].strip():
                    source["playlist_name"] = cells[3].strip()
        items.append({"url": url, "source": source})

if not items:
    raise SystemExit("No URLs found. Add a URL/Link column or one URL per line.")

with open(sources_path, "w", encoding="utf-8") as output:
    json.dump(items, output, ensure_ascii=False, indent=2)
with open(jobs_path, "w", encoding="ascii") as output:
    for index, item in enumerate(items, 1):
        encoded = base64.urlsafe_b64encode(item["url"].encode("utf-8")).decode("ascii")
        output.write(f"{index}\t{encoded}\n")
print(f"[listadeprogramasyt] Loaded {len(items)} input URL(s).", file=sys.stderr)
PYINPUT
    then
        rm -rf -- "$work_dir"; rm -f -- "$output_tmp"
        printf 'Error: could not parse TV90 input list.\n' >&2
        return 1
    fi

    : > "$results_manifest"
    : > "$errors_file"

    while IFS=$'\t' read -r index encoded_url; do
        [[ -n "$index" ]] || continue
        url="$("$python_bin" -c 'import base64,sys; s=sys.argv[1]; print(base64.urlsafe_b64decode(s+"="*(-len(s)%4)).decode("utf-8"))' "$encoded_url")" || continue
        result_file="$work_dir/result_${index}.json"
        printf '%s\n' "$result_file" >> "$results_manifest"

        local -a extraction_args=(--json "--$effective_mode" --scroll "$scroll" --type videos)
        ((pt_br)) && extraction_args+=(--pt-br)
        ((verbose)) && extraction_args+=(--verbose)

        printf '[%s] Extracting: %s (mode=%s)\n' "$index" "$url" "$effective_mode" >&2
        if ! youtubesearch "${extraction_args[@]}" -- "$url" > "$result_file"; then
            printf 'Extraction failed for: %s\n' "$url" >> "$errors_file"
            printf '[]\n' > "$result_file"
        fi
    done < "$jobs_file"

    # Merge yt-dlp details over existing row metadata, while preserving all
    # TV90 annotations and fallback values. Collection URLs expand to videos.
    if ! "$python_bin" - "$sources_json" "$results_manifest" "$output_tmp" "$errors_file" \
        "$title_filter" "$channel_filter" "$min_duration" "$max_duration" \
        "$min_views" "$max_views" "$after_filter" "$order" <<'PYOUTPUT'
import csv, datetime, json, re, sys
from pathlib import Path
from urllib.parse import parse_qs, urlparse

(sources_path, manifest_path, output_path, errors_path,
 title_filter, channel_filter, min_duration, max_duration,
 min_views, max_views, after_filter, order) = sys.argv[1:]

FIELDS = [
    "id", "title", "synopsis", "duration", "duration_string", "upload_date",
    "upload_date_iso", "channel", "channel_id", "tv90_channel", "url", "dia",
    "horarios", "kids", "musica", "is_original_entry", "playlist_name",
    "show_name", "weight", "review_note",
]
ALIASES = {"description": "synopsis", "descripition": "synopsis",
           "playlist": "playlist_name", "url_video": "url"}

def first(mapping, *keys):
    if not isinstance(mapping, dict):
        return None
    for key in keys:
        value = mapping.get(key)
        if value is not None and value != "":
            return value

def norm(value):
    return re.sub(r"[^a-z0-9]+", "_", str(value or "").strip().lower()).strip("_")

def source_value(source, key):
    value = source.get(ALIASES.get(key, key), "")
    return value if value not in (None, "") else ""

def clean(value):
    if value is None:
        return ""
    if isinstance(value, bool):
        return "yes" if value else "no"
    if isinstance(value, (dict, list)):
        value = json.dumps(value, ensure_ascii=False, separators=(",", ":"))
    return re.sub(r"[\t\r\n]+", " ", str(value)).strip()

def is_collection(url):
    try:
        parsed = urlparse(url)
        query = parse_qs(parsed.query)
    except Exception:
        return False
    host = (parsed.hostname or "").lower()
    if host != "youtube.com" and not host.endswith(".youtube.com"):
        return False
    path = parsed.path.rstrip("/").lower()
    return bool(
        re.fullmatch(r"/(?:channel/[^/]+|@[^/]+|c/[^/]+|user/[^/]+)/videos", path, re.I)
        or query.get("list") or path == "/playlist"
        or (path == "/results" and query.get("search_query"))
    )

def video_id_from_url(url):
    try:
        parsed = urlparse(url)
        query = parse_qs(parsed.query)
    except Exception:
        return ""
    if query.get("v"):
        return query["v"][0]
    if (parsed.hostname or "").lower().endswith("youtu.be"):
        return parsed.path.strip("/").split("/")[0]
    for prefix in ("/shorts/", "/embed/", "/live/"):
        if parsed.path.startswith(prefix):
            return parsed.path[len(prefix):].split("/")[0]
    return ""

def parse_duration(value):
    if value is None or value == "":
        return None
    if isinstance(value, (int, float)):
        return int(value)
    text = str(value).strip().lower()
    if text.isdigit():
        return int(text)
    if re.fullmatch(r"\d+(?::\d+){1,2}", text):
        parts = [int(part) for part in text.split(":")]
        return parts[0] * 3600 + parts[1] * 60 + parts[2] if len(parts) == 3 else parts[0] * 60 + parts[1]
    matches = re.findall(r"(\d+(?:\.\d+)?)\s*(hours?|hrs?|h|minutes?|mins?|m|seconds?|secs?|s)", text)
    if not matches:
        return None
    return int(sum(float(n) * (3600 if u.startswith(("h", "hr")) else 60 if u.startswith("m") else 1) for n, u in matches))

def parse_count(value):
    if value is None or value == "":
        return None
    if isinstance(value, (int, float)):
        return int(value)
    match = re.fullmatch(r"(\d+(?:\.\d+)?)([kmb]?)", str(value).lower().replace(",", "").replace(" ", "").strip())
    return int(float(match.group(1)) * {"": 1, "k": 1000, "m": 1000000, "b": 1000000000}[match.group(2)]) if match else None

def parse_date(value):
    if not value:
        return None
    text = str(value).strip().rstrip("*")
    for fmt in ("%Y%m%d", "%Y-%m-%d", "%Y/%m/%d", "%Y-%m"):
        try:
            return datetime.datetime.strptime(text, fmt).date()
        except ValueError:
            pass
    try:
        return datetime.datetime.fromisoformat(text.replace("Z", "+00:00")).date()
    except ValueError:
        return None

def normalize_date(value, estimated=False):
    if not value:
        return "", ""
    text = str(value).strip()
    estimated = estimated or text.endswith("*")
    parsed = parse_date(text)
    if parsed is None:
        return text, ""
    suffix = "*" if estimated else ""
    return parsed.strftime("%Y%m%d") + suffix, parsed.isoformat() + suffix

def duration_string(seconds):
    hours, remainder = divmod(seconds, 3600)
    minutes, seconds = divmod(remainder, 60)
    return f"{hours}:{minutes:02d}:{seconds:02d}" if hours else f"{minutes}:{seconds:02d}"

def metadata_for(item):
    metadata = dict(item.get("metadata")) if isinstance(item.get("metadata"), dict) else {}
    mapping = {
        "id": "id", "title": "title", "description": "description",
        "duration": "duration", "duration_string": "duration_string",
        "upload_date": "upload_date", "channel": "author", "uploader": "author",
        "channel_id": "channel_id", "channel_url": "author_url",
        "webpage_url": "url", "view_count": "views",
    }
    for key, source_key in mapping.items():
        value = item.get(source_key)
        if value not in (None, "") and metadata.get(key) in (None, ""):
            metadata[key] = value
    return metadata

def passes_filters(metadata, source):
    title = str(first(metadata, "title", "fulltitle") or source_value(source, "title"))
    channel = str(first(metadata, "uploader", "channel", "creator") or source_value(source, "channel"))
    if title_filter and title_filter.casefold() not in title.casefold():
        return False
    if channel_filter and channel_filter.casefold() not in channel.casefold():
        return False
    seconds = parse_duration(first(metadata, "duration", "duration_string") or source_value(source, "duration") or source_value(source, "duration_string"))
    lower, upper = parse_duration(min_duration), parse_duration(max_duration)
    if lower is not None and (seconds is None or seconds < lower):
        return False
    if upper is not None and (seconds is None or seconds > upper):
        return False
    views = parse_count(first(metadata, "view_count", "concurrent_view_count", "view_count_text"))
    lower_views, upper_views = parse_count(min_views), parse_count(max_views)
    if lower_views is not None and (views is None or views < lower_views):
        return False
    if upper_views is not None and (views is None or views > upper_views):
        return False
    minimum_date = parse_date(after_filter)
    if minimum_date is not None:
        uploaded = parse_date(first(metadata, "upload_date", "release_date", "upload_date_iso", "release_date_iso") or source_value(source, "upload_date") or source_value(source, "upload_date_iso"))
        if uploaded is None or uploaded < minimum_date:
            return False
    return True

def build_row(item, input_url, source):
    metadata = metadata_for(item)
    video_id = str(first(metadata, "id", "display_id") or source_value(source, "id") or video_id_from_url(input_url))
    title = first(metadata, "title", "fulltitle") or source_value(source, "title")
    synopsis = first(metadata, "description", "synopsis", "description_snippet", "descriptionSnippet") or source_value(source, "synopsis") or source_value(source, "description")
    duration_raw = first(metadata, "duration") or source_value(source, "duration")
    seconds = parse_duration(duration_raw)
    duration_text = str(seconds) if seconds is not None else str(source_value(source, "duration") or "")
    length = first(metadata, "duration_string") or first(item, "length") or (duration_string(seconds) if seconds is not None else "") or source_value(source, "duration_string")

    raw_date = first(metadata, "upload_date", "release_date", "upload_date_iso", "release_date_iso") or first(item, "upload_date") or source_value(source, "upload_date") or source_value(source, "upload_date_iso")
    upload_date, upload_date_iso = normalize_date(
        raw_date,
        bool(metadata.get("_upload_date_estimated")) or str(first(item, "upload_date") or "").endswith("*"),
    )
    explicit_iso = first(metadata, "upload_date_iso")
    if explicit_iso and not upload_date_iso:
        upload_date_iso = clean(explicit_iso)

    channel = first(metadata, "channel", "uploader", "creator") or first(item, "author") or source_value(source, "channel")
    channel_id = first(metadata, "channel_id", "uploader_id") or first(item, "channel_id") or source_value(source, "channel_id")
    url = first(metadata, "webpage_url", "original_url") or first(item, "url") or input_url
    if not str(url).startswith(("http://", "https://")) and video_id:
        url = f"https://www.youtube.com/watch?v={video_id}"

    row = {field: clean(source_value(source, field)) for field in FIELDS}
    row.update({
        "id": clean(video_id), "title": clean(title), "synopsis": clean(synopsis),
        "duration": clean(duration_text), "duration_string": clean(length),
        "upload_date": clean(upload_date), "upload_date_iso": clean(upload_date_iso),
        "channel": clean(channel), "channel_id": clean(channel_id), "url": clean(url),
        "is_original_entry": "no" if is_collection(input_url) else "yes",
    })
    channel_number = source_value(source, "tv90_channel_number")
    if channel_number:
        if not row["tv90_channel"]:
            row["tv90_channel"] = "|" + clean(channel_number)
        elif "|" not in row["tv90_channel"]:
            row["tv90_channel"] += "|" + clean(channel_number)
    row["playlist_name"] = clean(source_value(source, "playlist_name") or first(metadata, "playlist_title", "playlist") or "")
    row["show_name"] = clean(source_value(source, "show_name"))
    row["weight"] = clean(source_value(source, "weight"))
    row["review_note"] = clean(source_value(source, "review_note"))
    return row, metadata

sources = json.load(open(sources_path, encoding="utf-8"))
result_paths = [line.strip() for line in open(manifest_path, encoding="utf-8") if line.strip()]
errors = [line.strip() for line in open(errors_path, encoding="utf-8") if line.strip()]
records = []

for index, source_item in enumerate(sources):
    input_url = source_item["url"]
    source = {norm(key): value for key, value in (source_item.get("source") or {}).items()}
    payload = []
    if index < len(result_paths):
        try:
            payload = json.load(open(result_paths[index], encoding="utf-8-sig"))
        except Exception as exc:
            errors.append(f"Could not read extraction results for {input_url}: {exc}")
    if not isinstance(payload, list):
        payload = []

    # Preserve a single direct-video row if the extractor returned no record.
    if not payload and not is_collection(input_url):
        payload = [{
            "id": source_value(source, "id") or video_id_from_url(input_url),
            "url": input_url,
            "title": source_value(source, "title"),
            "description": source_value(source, "synopsis") or source_value(source, "description"),
            "metadata": {
                "duration": source_value(source, "duration"),
                "upload_date": source_value(source, "upload_date"),
                "channel": source_value(source, "channel"),
                "webpage_url": input_url,
            },
        }]

    for item in payload:
        if not isinstance(item, dict):
            continue
        metadata = metadata_for(item)
        if passes_filters(metadata, source):
            records.append((*build_row(item, input_url, source), len(records)))

def sort_key(record):
    row, metadata, index = record
    if order == "title":
        return (not bool(row["title"]), row["title"].casefold(), index)
    if order == "views":
        views = parse_count(first(metadata, "view_count", "concurrent_view_count", "view_count_text"))
        return (views is None, -(views or 0), index)
    if order in {"date", "newest", "oldest"}:
        uploaded = parse_date(row["upload_date_iso"] or row["upload_date"])
        if order == "oldest":
            return (uploaded is None, uploaded or datetime.date.max, index)
        return (uploaded is None, -(uploaded.toordinal() if uploaded else 0), index)
    return (False, index)

if order != "relevance":
    records.sort(key=sort_key)

with open(output_path, "w", encoding="utf-8-sig", newline="") as output:
    writer = csv.DictWriter(output, fieldnames=FIELDS, delimiter="\t", lineterminator="\n",
                            quoting=csv.QUOTE_MINIMAL, extrasaction="ignore")
    writer.writeheader()
    for row, _metadata, _index in records:
        writer.writerow(row)

print(f"\nFinished. Input URLs: {len(sources)} | Output video rows: {len(records)}")
print(f"Output: {output_path}")
if errors:
    error_path = Path(output_path).with_suffix(Path(output_path).suffix + ".errors.txt")
    error_path.write_text("\n".join(errors) + "\n", encoding="utf-8")
    print(f"Warnings/errors: {len(errors)} (see {error_path})")
PYOUTPUT
    then
        rm -rf -- "$work_dir"; rm -f -- "$output_tmp"
        printf 'Error: could not build enriched TV90 TSV.\n' >&2
        return 1
    fi

    if ! mv -f -- "$output_tmp" "$output"; then
        rm -rf -- "$work_dir"; rm -f -- "$output_tmp"
        printf 'Error: could not save output file: %s\n' "$output" >&2
        return 1
    fi
    rm -rf -- "$work_dir"
    return 0
}


# =====================================================================
# listadeprogramasyt
# Canal90Lista adapter. Canal90Lista TSV formatting lives only here.
# =====================================================================
function listadeprogramasyt() {
    local scroll="1000000"
    local mode="fast"
    local mode_explicit=0
    local pt_br=1
    local output=""
    local input=""
    local extrairano=""
    local start_yy end_yy year_num short_year
    local total_searches=0 search_index=0 query batch_json batch_result_count
    local end_options=0
    local type_explicit=0
    local requested_type="videos"
    local title_filter=""
    local channel_filter=""
    local min_duration=""
    local max_duration=""
    local min_views=""
    local max_views=""
    local after_filter=""
    local order="relevance"
    local verbose=0
    local timestamp=""
    local output_dir=""
    local output_base=""
    local output_tmp=""
    local work_dir=""
    local json_tmp=""
    local metadata_fallback_urls=""
    local metadata_fallback_json=""
    local metadata_fallback_count=0
    local python_bin="python3"
    local arg
    local -a forwarded=()
    local -a search_queries=()
    local -a batch_json_files=()

    if ! command -v "$python_bin" >/dev/null 2>&1; then
        printf 'Error: python3 was not found in PATH.\n' >&2
        return 127
    fi

    while (($#)); do
        arg="$1"

        if ((end_options)); then
            input+="${input:+ }$arg"
            shift
            continue
        fi

        case "$arg" in
            --)
                end_options=1
                ;;
            --scroll)
                if (($# < 2)) || [[ ! "${2:-}" =~ ^[0-9]+$ ]] || [[ ! "${2:-}" =~ [1-9] ]]; then
                    printf 'Error: --scroll requires a positive integer.\n' >&2
                    return 2
                fi
                scroll="$2"
                shift
                ;;
            --output|-o)
                if (($# < 2)) || [[ -z "${2:-}" ]]; then
                    printf 'Error: %s requires a filename.\n' "$arg" >&2
                    return 2
                fi
                output="$2"
                shift
                ;;
            --extrairano)
                if (($# < 2)) || [[ -z "${2:-}" ]]; then
                    printf 'Error: --extrairano requires a range such as 90-99.\n' >&2
                    return 2
                fi
                extrairano="$2"
                shift
                ;;
            --fast)
                mode="fast"
                mode_explicit=1
                ;;
            --full)
                mode="full"
                mode_explicit=1
                ;;
            --pt|--pt-br)
                pt_br=1
                ;;
            --no-pt|--no-pt-br)
                pt_br=0
                ;;
            --type)
                if (($# < 2)) || [[ -z "${2:-}" ]]; then
                    printf 'Error: %s requires a value.\n' "$arg" >&2
                    return 2
                fi
                forwarded+=(--type "$2")
                requested_type="${2,,}"
                type_explicit=1
                shift
                ;;
            --min-duration|--max-duration|--title|--channel|--min-views|--max-views|--after|--order|--sort)
                if (($# < 2)) || [[ -z "${2:-}" ]]; then
                    printf 'Error: %s requires a value.\n' "$arg" >&2
                    return 2
                fi
                forwarded+=("$arg" "$2")
                case "$arg" in
                    --min-duration) min_duration="$2" ;;
                    --max-duration) max_duration="$2" ;;
                    --title) title_filter="$2" ;;
                    --channel) channel_filter="$2" ;;
                    --min-views) min_views="$2" ;;
                    --max-views) max_views="$2" ;;
                    --after) after_filter="$2" ;;
                    --order|--sort) order="${2,,}" ;;
                esac
                shift
                ;;
            --verbose|-v)
                forwarded+=("$arg")
                verbose=1
                ;;
            --help|-h)
                cat <<'HELP'
Usage:
  listadeprogramasyt [OPTIONS] 'SEARCH QUERY'
  listadeprogramasyt [OPTIONS] 'YOUTUBE_SEARCH_URL'
  listadeprogramasyt [OPTIONS] tv90-list.tsv

Search query examples (quote the complete query with single quotes):
  listadeprogramasyt '"program name" (1991|1992|1993|1994)'
  listadeprogramasyt 'intitle:"program name" intitle:(1991|1992|1993|1994)'
  listadeprogramasyt '"phrase one"|"phrase two" -excluded'
  listadeprogramasyt --fast --scroll 10000 'ordinary multi-word search terms'
  listadeprogramasyt 'intitle:"Jornal Nacional"' --extrairano "90-99"
  extrairanos90 'intitle:"Jornal Nacional"'
  listadeprogramasyt -- '-excluded term'

The outer single quotes are shell quoting only. Inner quotes, | alternatives,
parentheses, minus terms, and other query text are passed through unchanged.

Options:
  --scroll N       Maximum videos per input URL (default: 1000000)
  --output FILE    Output TSV filename (default: timestamp.tsv for searches;
                   <input>_enriquecida.tsv for a TV90 list)
  -o FILE          Alias for --output
  --extrairano A-B Run two searches per year in the inclusive range (e.g. 90-99
                   runs intitle:(90), intitle:(1990), ... intitle:(99), intitle:(1999))
  --fast           Fast extraction (explicit opt-out from TV90 full extraction)
  --full           Full metadata extraction (default for TV90 list inputs)
                   In --fast mode, entries missing BOTH channel and description
                   are automatically retried by video URL using full metadata.
  --pt-br          Brazilian Portuguese preference (default)
  --no-pt-br       Disable Portuguese preference
  --type TYPE      Override the default videos-only filter
  --title TEXT     Forward a title filter
  --channel TEXT   Forward a channel filter
  --min-duration N Forward a minimum-duration filter
  --max-duration N Forward a maximum-duration filter
  --min-views N    Forward a minimum-views filter
  --max-views N    Forward a maximum-views filter
  --after DATE     Forward a date filter
  --order VALUE    Forward a sort order
  --verbose, -v    Verbose yt-dlp diagnostics
HELP
                return 0
                ;;
            -*)
                printf 'Unknown option: %s\n' "$arg" >&2
                printf 'Use --help to see supported options.\n' >&2
                return 2
                ;;
            *)
                input+="${input:+ }$arg"
                ;;
        esac
        shift
    done

    if [[ -z "$input" ]]; then
        printf 'Error: provide a YouTube search URL, query, or TV90 TSV/TXT file.\n' >&2
        return 2
    fi

    # Local TV90 lists are enriched inside this Bash command, reusing the
    # existing youtubesearch()/yt-dlp pipeline for every input URL.
    if [[ -f "$input" ]]; then
        if [[ -n "$extrairano" ]]; then
            printf 'Error: --extrairano applies to search queries, not input TSV files.\n' >&2
            return 2
        fi
        if [[ "$requested_type" != "videos" && "$requested_type" != "video" && "$requested_type" != "all" ]]; then
            printf 'Error: TV90 input-list mode only accepts video entries (--type videos).\n' >&2
            return 2
        fi
        _listadeprogramasyt_enrich_file \
            "$input" "$output" "$mode" "$mode_explicit" "$scroll" "$pt_br" "$verbose" \
            "$title_filter" "$channel_filter" "$min_duration" "$max_duration" \
            "$min_views" "$max_views" "$after_filter" "$order"
        return $?
    fi

    # A channel's /videos tab is a playlist. Prefer full metadata automatically,
    # unless the caller explicitly requests --fast.
    if _youtubesearch_is_channel_videos_url "$input"; then
        if ((!mode_explicit)); then
            mode="full"
        fi
        printf '[listadeprogramasyt] Channel Videos tab detected; extracting all entries as a playlist (mode=%s).\n' "$mode" >&2
    fi

    # Expand the requested inclusive year range into YY and 19YY searches.
    if [[ -n "$extrairano" ]]; then
        if [[ "$input" =~ ^https?:// ]]; then
            printf 'Error: --extrairano requires a raw YouTube search query, not a URL.\n' >&2
            return 2
        fi

        if [[ "$extrairano" =~ ^([0-9]{2})-([0-9]{2})$ ]]; then
            start_yy=$((10#${BASH_REMATCH[1]}))
            end_yy=$((10#${BASH_REMATCH[2]}))
        elif [[ "$extrairano" =~ ^19([0-9]{2})-19([0-9]{2})$ ]]; then
            start_yy=$((10#${BASH_REMATCH[1]}))
            end_yy=$((10#${BASH_REMATCH[2]}))
        else
            printf 'Error: invalid --extrairano range: %s\n' "$extrairano" >&2
            printf 'Use a two-digit range such as 90-99 or a full range such as 1990-1999.\n' >&2
            return 2
        fi

        if ((start_yy > end_yy)); then
            printf 'Error: --extrairano start year must not exceed end year.\n' >&2
            return 2
        fi

        total_searches=$(((end_yy - start_yy + 1) * 2))

        for ((year_num=start_yy; year_num<=end_yy; year_num++)); do
            printf -v short_year '%02d' "$year_num"
            search_queries+=("${input} intitle:(${short_year})")
            search_queries+=("${input} intitle:(19${short_year})")
        done
    else
        search_queries=("$input")
    fi

    # Keep raw query text intact. Do not parse or rewrite search operators,
    # phrases, quotes, | alternatives, parentheses, or minus terms. The shell
    # must receive the whole expression as an argument, so quote it at the
    # call site. A leading-dash query can be supplied after this function's
    # -- end-of-options marker.

    # Add/replace td_type=video on YouTube search-result URLs.
    input="$(
        "$python_bin" - "$input" <<'PYURL'
import sys
from urllib.parse import urlsplit, urlunsplit, parse_qsl, urlencode

value = sys.argv[1]
try:
    p = urlsplit(value)
    host = (p.hostname or "").lower()
    if p.scheme in ("http", "https") and host in {
        "youtube.com", "www.youtube.com", "m.youtube.com"
    } and p.path.rstrip("/") == "/results":
        pairs = parse_qsl(p.query, keep_blank_values=True)
        out = []
        replaced = False
        for key, val in pairs:
            if key == "td_type":
                if not replaced:
                    out.append(("td_type", "video"))
                    replaced = True
            else:
                out.append((key, val))
        if not replaced:
            out.append(("td_type", "video"))
        value = urlunsplit((p.scheme, p.netloc, p.path, urlencode(out, doseq=True), p.fragment))
except Exception:
    pass
print(value)
PYURL
    )" || return 1

    if [[ -z "$output" ]]; then
        timestamp="${currentnunixtime:-}"
        if [[ ! "$timestamp" =~ ^[0-9]+$ ]] || [[ ! "$timestamp" =~ [1-9] ]]; then
            timestamp="$(date +%s)" || return 1
        fi
        output="${timestamp}.tsv"
    fi

    output_dir="$(dirname -- "$output")"
    output_base="$(basename -- "$output")"

    if ! mkdir -p -- "$output_dir"; then
        printf 'Error: could not create output directory: %s\n' "$output_dir" >&2
        return 1
    fi

    work_dir="$(mktemp -d "${TMPDIR:-/tmp}/listadeprogramasyt.XXXXXX")" || {
        printf 'Error: could not create a temporary directory.\n' >&2
        return 1
    }

    json_tmp="$work_dir/youtubesearch.json"
    output_tmp="$(mktemp "${output_dir}/.${output_base}.tmp.XXXXXX")" || {
        rm -rf -- "$work_dir"
        printf 'Error: could not create a temporary output file.\n' >&2
        return 1
    }

    local -a search_args=(--json "--$mode" --scroll "$scroll")
    ((pt_br)) && search_args+=(--pt-br)
    if ((!type_explicit)); then
        search_args+=(--type videos)
    fi
    search_args+=("${forwarded[@]}")

    # The explicit -- makes the complete input opaque to youtubesearch's
    # option parser. This also supports valid search expressions beginning
    # with a minus sign (for example, '-excluded term').
    if [[ -n "$extrairano" ]]; then
        for query in "${search_queries[@]}"; do
            ((search_index+=1))
            printf -v batch_json '%s/search_%02d.json' "$work_dir" "$search_index"

            if ! youtubesearch "${search_args[@]}" -- "$query" > "$batch_json"; then
                rm -rf -- "$work_dir"
                rm -f -- "$output_tmp"
                printf 'Error: youtubesearch failed on batch query %s/%s.\n' \
                    "$search_index" "$total_searches" >&2
                return 1
            fi

            # Count the entries returned by this individual search before
            # cross-search deduplication, so the progress line reports the
            # actual extraction count for this batch.
            if ! batch_result_count="$("$python_bin" - "$batch_json" <<'PYCOUNT'
import json
import sys

with open(sys.argv[1], "r", encoding="utf-8") as source:
    payload = json.load(source)

if not isinstance(payload, list):
    raise SystemExit("Expected a JSON array from youtubesearch.")

print(sum(1 for item in payload if isinstance(item, dict)))
PYCOUNT
            )"; then
                rm -rf -- "$work_dir"
                rm -f -- "$output_tmp"
                printf 'Error: could not count results for batch query %s/%s.\n' \
                    "$search_index" "$total_searches" >&2
                return 1
            fi

            printf '[extrairano %02d/%02d] %s [%s results]\n' \
                "$search_index" "$total_searches" "$query" "$batch_result_count" >&2

            batch_json_files+=("$batch_json")
        done

        # Join the JSON arrays into one, removing repeated videos by ID.
        if ! "$python_bin" - "$json_tmp" "${batch_json_files[@]}" <<'PYBATCH'
import json
import sys

output_path = sys.argv[1]
input_paths = sys.argv[2:]
results = []
seen_ids = set()

for path in input_paths:
    with open(path, "r", encoding="utf-8") as source:
        payload = json.load(source)

    if not isinstance(payload, list):
        raise SystemExit(f"Expected a JSON array in {path}")

    for item in payload:
        if not isinstance(item, dict):
            continue

        metadata = item.get("metadata")
        if not isinstance(metadata, dict):
            metadata = {}

        video_id = item.get("id") or metadata.get("id") or metadata.get("display_id")
        if video_id:
            video_id = str(video_id)
            if video_id in seen_ids:
                continue
            seen_ids.add(video_id)

        results.append(item)

with open(output_path, "w", encoding="utf-8") as output:
    json.dump(results, output, ensure_ascii=False, indent=2)
    output.write("\n")
PYBATCH
        then
            rm -rf -- "$work_dir"
            rm -f -- "$output_tmp"
            printf 'Error: could not combine JSON results from the year searches.\n' >&2
            return 1
        fi
    else
        if ! youtubesearch "${search_args[@]}" -- "$input" > "$json_tmp"; then
            rm -rf -- "$work_dir"
            rm -f -- "$output_tmp"
            printf 'Error: youtubesearch extraction failed.\n' >&2
            return 1
        fi
    fi

    # Fast/flat YouTube search results can occasionally contain a title,
    # date and duration but omit BOTH the channel name and description.
    # These fields are not recoverable from the TSV converter itself. For
    # only those incomplete entries, fetch full metadata by video URL in one
    # yt-dlp batch. This avoids switching every search to expensive --full.
    if [[ "$mode" == "fast" ]]; then
        metadata_fallback_urls="$work_dir/metadata_fallback_urls.txt"
        metadata_fallback_json="$work_dir/metadata_fallback.json"

        if ! "$python_bin" - "$json_tmp" "$metadata_fallback_urls" <<'PYNEEDMETA'
import json
import sys

source_path, output_path = sys.argv[1:3]

def first(mapping, *keys):
    if not isinstance(mapping, dict):
        return None
    for key in keys:
        value = mapping.get(key)
        if value is not None and value != "":
            return value
    return None

with open(source_path, "r", encoding="utf-8") as source:
    payload = json.load(source)

if not isinstance(payload, list):
    raise SystemExit("Expected a JSON array before metadata fallback.")

urls = []
seen = set()
for item in payload:
    if not isinstance(item, dict):
        continue
    metadata = item.get("metadata")
    if not isinstance(metadata, dict):
        metadata = {}

    channel = first(item, "author", "channel", "uploader") or first(
        metadata, "uploader", "channel", "creator"
    )
    description = first(item, "description") or first(
        metadata, "description", "description_snippet", "descriptionSnippet"
    )

    # Retry only when BOTH fields are missing. Description is frequently
    # omitted by flat search responses, so retrying every description-only
    # gap would cause unnecessary full-video requests.
    if channel or description:
        continue

    url = first(item, "url", "webpage_url", "original_url") or first(
        metadata, "webpage_url", "original_url", "url"
    )
    video_id = first(item, "id") or first(metadata, "id", "display_id")
    if not url and video_id:
        url = f"https://www.youtube.com/watch?v={video_id}"

    if url and url not in seen:
        seen.add(url)
        urls.append(str(url))

with open(output_path, "w", encoding="utf-8") as output:
    for url in urls:
        output.write(url.replace("\n", "").replace("\r", "") + "\n")
PYNEEDMETA
        then
            printf 'Warning: could not identify entries needing metadata recovery; continuing with the original results.\n' >&2
        elif [[ -s "$metadata_fallback_urls" ]]; then
            local -a fallback_args=(--json --full --type videos)
            ((pt_br)) && fallback_args+=(--pt-br)

            if youtubesearch "${fallback_args[@]}" --batch-file "$metadata_fallback_urls" > "$metadata_fallback_json"; then
                if metadata_fallback_count="$("$python_bin" - "$json_tmp" "$metadata_fallback_json" <<'PYMERGEMETA'
import json
import sys

base_path, fallback_path = sys.argv[1:3]

def get_id(item):
    metadata = item.get("metadata") if isinstance(item.get("metadata"), dict) else {}
    value = item.get("id") or metadata.get("id") or metadata.get("display_id")
    return str(value) if value else ""

def nonempty(value):
    return value is not None and value != ""

with open(base_path, "r", encoding="utf-8") as source:
    base = json.load(source)
with open(fallback_path, "r", encoding="utf-8") as source:
    hydrated = json.load(source)

if not isinstance(base, list) or not isinstance(hydrated, list):
    raise SystemExit("Expected JSON arrays for metadata recovery.")

lookup = {}
for item in hydrated:
    if isinstance(item, dict):
        key = get_id(item)
        if key:
            lookup[key] = item

recovered = 0
metadata_keys = (
    "description", "description_snippet", "descriptionSnippet",
    "uploader", "channel", "creator", "channel_id", "uploader_id",
    "channel_url", "uploader_url",
)

for item in base:
    if not isinstance(item, dict):
        continue
    match = lookup.get(get_id(item))
    if not match:
        continue

    before = (
        item.get("author") or item.get("description")
    )
    match_meta = match.get("metadata") if isinstance(match.get("metadata"), dict) else {}
    item_meta = item.get("metadata")
    if not isinstance(item_meta, dict):
        item_meta = {}
        item["metadata"] = item_meta

    for key in ("author", "author_url", "channel_id", "description"):
        if not nonempty(item.get(key)) and nonempty(match.get(key)):
            item[key] = match[key]

    for key in metadata_keys:
        if not nonempty(item_meta.get(key)) and nonempty(match_meta.get(key)):
            item_meta[key] = match_meta[key]

    after = item.get("author") or item.get("description")
    if not before and after:
        recovered += 1

with open(base_path, "w", encoding="utf-8") as output:
    json.dump(base, output, ensure_ascii=False, indent=2)
    output.write("\n")

print(recovered)
PYMERGEMETA
                )"; then
                    printf '[metadata fallback] Recovered channel/description for %s incomplete video(s).\n' \
                        "$metadata_fallback_count" >&2
                else
                    printf 'Warning: could not merge recovered metadata; using the original search results.\n' >&2
                fi
            else
                printf 'Warning: full metadata fallback failed; using the original search results.\n' >&2
            fi
        fi
    fi

    if ! "$python_bin" - "$json_tmp" "$output_tmp" <<'PYCONVERTER'
import sys
import json
import re
import datetime

input_path, output_path = sys.argv[1:3]

COLUMNS = [
    "id", "title", "synopsis", "duration", "duration_string",
    "upload_date", "upload_date_iso", "channel", "channel_id",
    "tv90_channel", "url", "dia", "horarios", "kids", "musica",
    "is_original_entry", "playlist_name", "show_name", "weight", "review_note",
]


def first(mapping, *keys):
    for key in keys:
        value = mapping.get(key)
        if value is not None and value != "":
            return value
    return None


def clean(value):
    if value is None:
        return ""
    if isinstance(value, bool):
        return "yes" if value else "no"
    if isinstance(value, (dict, list)):
        value = json.dumps(value, ensure_ascii=False, separators=(",", ":"))
    return re.sub(r"[\t\r\n]+", " ", str(value)).strip()


def custom_value(metadata, key, default=""):
    return clean(metadata.get(key, default))


def as_int_duration(value):
    if value is None or value == "":
        return ""
    if isinstance(value, (int, float)):
        return str(int(value))
    text = str(value).strip()
    if text.isdigit():
        return text
    if re.fullmatch(r"\d+(?::\d+){1,2}", text):
        parts = [int(x) for x in text.split(":")]
        if len(parts) == 2:
            return str(parts[0] * 60 + parts[1])
        return str(parts[0] * 3600 + parts[1] * 60 + parts[2])
    return ""


def duration_string(item, metadata, seconds_text):
    existing = first(item, "duration_string", "length")
    if existing:
        return clean(existing)
    raw = first(metadata, "duration_string")
    if raw:
        return clean(raw)
    if seconds_text == "":
        return ""
    seconds = int(seconds_text)
    hours, rem = divmod(seconds, 3600)
    minutes, seconds = divmod(rem, 60)
    return f"{hours}:{minutes:02d}:{seconds:02d}" if hours else f"{minutes}:{seconds:02d}"


def normalize_upload_date(item, metadata):
    raw_value = first(item, "upload_date") or first(metadata, "upload_date")
    raw = clean(raw_value)
    estimated = raw.endswith("*") or bool(metadata.get("_upload_date_estimated"))
    raw = raw.rstrip("*")

    parsed = None
    for fmt in ("%Y%m%d", "%Y-%m-%d", "%Y/%m/%d"):
        try:
            parsed = datetime.datetime.strptime(raw, fmt).date()
            break
        except (ValueError, TypeError):
            pass

    if parsed is None:
        return (raw + ("*" if estimated else "") if raw else "", "")

    suffix = "*" if estimated else ""
    return parsed.strftime("%Y%m%d") + suffix, parsed.strftime("%Y-%m-%d") + suffix


def extract_description(item, metadata):
    value = item.get("description")
    if value is None:
        value = first(metadata, "description", "description_snippet", "descriptionSnippet")
    if value is None:
        return ""
    return value if isinstance(value, str) else str(value)


with open(input_path, "r", encoding="utf-8") as stream:
    payload = json.load(stream)

if not isinstance(payload, list):
    raise SystemExit("Expected youtubesearch --json to return a JSON array.")

with open(output_path, "w", encoding="utf-8", newline="") as output:
    output.write("\t".join(COLUMNS) + "\n")

    for item in payload:
        if not isinstance(item, dict):
            continue

        metadata = item.get("metadata")
        if not isinstance(metadata, dict):
            metadata = {}

        video_id = clean(first(item, "id") or first(metadata, "id", "display_id"))
        title = clean(first(item, "title") or first(metadata, "title", "fulltitle"))

        # Convert description to plain text:
        # remove newlines, tabs, carriage returns and collapse whitespace.
        raw_description = extract_description(item, metadata)
        description = re.sub(r"[\t\r\n]+", " ", str(raw_description or "")).strip()
        description = re.sub(r" +", " ", description)

        duration_raw = first(item, "duration")
        if duration_raw is None:
            duration_raw = first(metadata, "duration", "duration_string")
        duration = as_int_duration(duration_raw)
        duration_text = duration_string(item, metadata, duration)

        upload_date, upload_date_iso = normalize_upload_date(item, metadata)
        channel = clean(first(item, "author") or first(metadata, "uploader", "channel", "creator"))
        channel_id = clean(first(item, "channel_id") or first(metadata, "channel_id", "uploader_id"))

        url = clean(first(item, "url") or first(metadata, "webpage_url", "original_url", "url"))
        if not url and video_id:
            url = f"https://www.youtube.com/watch?v={video_id}"

        tv90_channel = custom_value(metadata, "tv90_channel")
        dia = custom_value(metadata, "dia")
        horarios = custom_value(metadata, "horarios")
        kids = custom_value(metadata, "kids")
        musica = custom_value(metadata, "musica")

        playlist_name = clean(first(metadata, "playlist_title", "playlist"))
        show_name = custom_value(metadata, "show_name")
        is_original_entry = custom_value(metadata, "is_original_entry")
        if not is_original_entry:
            is_original_entry = "no" if first(metadata, "playlist_id", "playlist_title") else "yes"
        weight = custom_value(metadata, "weight")
        review_note = custom_value(metadata, "review_note")

        row = [
            video_id, title, description, duration, duration_text,
            upload_date, upload_date_iso, channel, channel_id, tv90_channel,
            url, dia, horarios, kids, musica, is_original_entry, playlist_name,
            show_name, weight, review_note,
        ]

        # All values are already cleaned / plain-text.
        row = [clean(value) for value in row]
        output.write("\t".join(row) + "\n")
PYCONVERTER
    then
        rm -rf -- "$work_dir"
        rm -f -- "$output_tmp"
        printf 'Error: could not convert generic JSON into Canal90Lista TSV.\n' >&2
        return 1
    fi

    if ! mv -f -- "$output_tmp" "$output"; then
        rm -rf -- "$work_dir"
        rm -f -- "$output_tmp"
        printf 'Error: could not save output file: %s\n' "$output" >&2
        return 1
    fi

    local result_count
    result_count="$(awk 'END { if (NR > 0) print NR - 1; else print 0 }' "$output")"
    rm -rf -- "$work_dir"
    printf 'Saved %s Canal90Lista rows to: %s\n' "$result_count" "$output"
}

# Convenience shortcut: run all 20 searches for the 1990-1999 decade.
# Usage: extrairanos90 'intitle:"Jornal Nacional"'
function extrairanos90() {
    listadeprogramasyt --extrairano "90-99" "$@"
}

# Hide Ctrl+C and other control-character echoes
case $- in *i*) stty -echoctl 2>/dev/null ;; esac
