#!/usr/bin/env python

import subprocess
import json
import sys
import os
import datetime


def run_command(cmd: str):
    print(f">>> {cmd}")
    with subprocess.Popen(cmd, stdout=subprocess.PIPE, bufsize=1, text=True) as p:
        for line in p.stdout:
            print(line, end="")  # process line here


def render_all(template_path: str):
    with open("processed/data.json", 'r') as infile:
        data = json.load(infile)

    needs_own_rss = []
    
    all_events = []
    
    for filename in os.listdir("processed"):
        if not filename.endswith(".md"):
            continue
        
        name = data["file_to_name"][filename]
        target = data["name_to_url"][name]
        template_name = data["metadata"][filename]["template"]

        pandoc_flags = None
        if "pandoc_flags" in data["metadata"][filename]:
            pandoc_flags = data["metadata"][filename]["pandoc_flags"]

        input_path = f"processed/{filename}"
        output_path = f"output/{target}.html"
        template_file = f"{template_path}/{template_name}.html"

        render_file(input_path, output_path, template_file, pandoc_flags)
        
        if "changes" in data["metadata"][filename]:
            needs_own_rss.append(filename)


    # sort files by published date for main RSS feed
    metadata = data["metadata"]
    sorted_metadata = sorted(metadata, key=lambda x: datetime.strptime(x["published"], format="%Y-%m-%d"))
    
    # TODO: need a combination of edited/published


def render_file(input_filename: str, output_filepath: str, template_file: str, pandoc_flags: str = None):
    if pandoc_flags is None:
        pandoc_flags = "--from markdown+backtick_code_blocks+yaml_metadata_block+tex_math_dollars+auto_identifiers+fenced_code_attributes-implicit_figures --mathml --toc"

    pandoc_cmd = f"pandoc -i \"{input_filename}\" -o \"{output_filepath}\" --template \"{template_file}\" {pandoc_flags} "
    
    run_command(pandoc_cmd)


if __name__ == "__main__":
    workdir = sys.argv[1]
    os.chdir(workdir)
    template_path = sys.argv[2]

    render_all(template_path)
