#!/usr/bin/env bash


notes_path="$1"
extract_tag="$2"
workdir="$3"
echo "Pulling #${extract_tag} notes from ${notes_path}"

rm -rf "${workdir}/notes"
mkdir "${workdir}/notes"
mkdir "${workdir}/notes/attachments"

pushd "${notes_path}" || exit

rg "#${extract_tag}" --no-heading --sort=path | cut -d : -f 1 | uniq | xargs -I src cp src "${workdir}/notes/"

# get list of names
names="$(ls ${workdir}/notes/*.md)"

# extract edit times
git ls-tree -r --name-only HEAD | while read filename; do
  if [[ "${names}" =~ .*$filename.* ]]; then
    echo "Found edit time for ${filename}"
    modify_time=$(git log -1 --format="%ai" -- "${filename}")
    echo "${filename}:${modify_time}" >> "${workdir}/notes/editdata.dat"
  fi
done

# extract any images/attachments found (anything with an actual extension)
rg "#${extract_tag}" --no-heading --sort=path | cut -d : -f 1 | uniq | xargs -d "\n" rg --no-heading -e "\[\[.*\.(jpg|png|svg|JPG|PNG|SVG|txt|pdf)\]\]" | cut -d : -f 2 | sed -r -e "s/.*\[\[([a-zA-Z0-9\-\_\.\s[:space:]]*)\]\]/\1/g" | xargs -I src cp attachments/src "${workdir}/notes/attachments/"


# scale down any images with imagemagic
# (see https://www.imagemagick.org/script/command-line-processing.php#geometry)
for imgfilename in "${workdir}"/notes/attachments/*.{jpg,JPG,png,PNG};
do
  echo -e "Scaling ${imgfilename}..."
  # magick "${imgfilename}" -resize "800x800>" "${imgfilename}"
  magick "${imgfilename}" -sample "800x800>" "${imgfilename}"
  exiftool -all= "${imgfilename}" -overwrite_original
done


popd || exit
