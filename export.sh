#!/usr/bin/env bash

notes_path="$1"
extract_tag="$2"
export_path="$3"
workdir="$4"
template_path="$5"

# script_path="$(dirname $(realpath $0))"

rm -rf "${workdir}/notes"
rm -rf "${workdir}/processed"
rm -rf "${workdir}/output"

echo "Extracting public notes..."
./extract-notes.sh "${notes_path}" "${extract_tag}" "${workdir}"
echo "Processing..."
./process.py "${workdir}" "${extract_tag}"
echo "Rendering..."
./render-all.py "${workdir}" "${template_path}"
echo "Copying resources..."
./copy-resources.sh
echo "Exporting to ${export_path}..."
rsync -r "${workdir}/output/*" "${export_path}" --info=progress2
