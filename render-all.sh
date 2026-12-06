#!/usr/bin/env bash

workdir="$1"

pushd "${workdir}" || exit

rm -rf output

for file in processed/*.md; do
  mdname=$(basename "${file}")
  echo "${mdname}"
  ./render.sh "${mdname}"
done
