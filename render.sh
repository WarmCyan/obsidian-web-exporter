#!/usr/bin/env bash


filename="$1"
template_path="$2"
workdir="$3"

script_path="$(dirname $(realpath $0))"

target=$(./get-target.py "${filename}")
target_dirpath=$(dirname "${target}")

mkdir -p "output/${target_dirpath}"
# --standalone?
pandoc -i "processed/${filename}" -o "output/${target}.html" --from markdown+backtick_code_blocks+yaml_metadata_block+tex_math_dollars+auto_identifiers+fenced_code_attributes-implicit_figures --mathml  --toc --template "${script_path}/template/main.html"

