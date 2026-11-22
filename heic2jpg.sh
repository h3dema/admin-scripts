#!/usr/bin/env bash
#
# Depends on magick and libraries
# sudo apt install imagemagick
# sudo apt install --only-upgrade libheif1 && sudo apt install -y libheif-plugin-libde265
#
# Default quality (90), keep originals
# ./heic2jpg.sh /path/to/photos
#
# Custom quality (80), keep originals
# ./heic2jpg.sh -q 80 /path/to/photos
#
# Default quality (90) and delete original .heic files after conversion
# ./heic2jpg.sh -rm /path/to/photos
#
# Custom quality (85) and delete originals (flags can go before or after the path)
# ./heic2jpg.sh -q 85 -rm /path/to/photos

set -euo pipefail

quality=90
delete_originals=false
target_dir=""

usage() {
    echo "Usage: $0 [-q <1-100>] [-rm] <target_directory>" >&2
    exit 1
}

while [ "$#" -gt 0 ]; do
    case "$1" in
        -q)
            if [ "$#" -lt 2 ]; then
                echo "Error: -q requires a quality value (1-100)." >&2
                usage
            fi
            quality="$2"
            shift 2
            ;;
        -rm)
            delete_originals=true
            shift
            ;;
        --)
            shift
            break
            ;;
        -*)
            echo "Error: Unknown option '$1'" >&2
            usage
            ;;
        *)
            if [ -n "$target_dir" ]; then
                echo "Error: Unexpected argument '$1'" >&2
                usage
            fi
            target_dir="$1"
            shift
            ;;
    esac
done

# Allow a trailing directory after '--'
if [ -z "$target_dir" ] && [ "$#" -gt 0 ]; then
    target_dir="$1"
    shift
fi

if [ "$#" -gt 0 ] || [ -z "$target_dir" ]; then
    usage
fi

if ! [[ "$quality" =~ ^[0-9]+$ ]] || [ "$quality" -lt 1 ] || [ "$quality" -gt 100 ]; then
    echo "Error: Quality must be an integer between 1 and 100 (got '$quality')." >&2
    exit 1
fi

if [ ! -d "$target_dir" ]; then
    echo "Error: '$target_dir' is not a valid directory." >&2
    exit 1
fi

if ! command -v magick >/dev/null 2>&1; then
    echo "Error: 'magick' (ImageMagick) is not installed or not in PATH." >&2
    exit 1
fi

while IFS= read -r -d '' file; do
    output_file="${file%.*}.jpg"

    echo "Converting (q=$quality): $file -> $output_file"
    magick "$file" -quality "$quality" "$output_file"

    if [ "$delete_originals" = true ]; then
        echo "Removing original: $file"
        rm -- "$file"
    fi
done < <(find "$target_dir" -type f -iname "*.heic" -print0)

echo "Done."
