#!/bin/bash

for file in ./up/*
do
  name=$(echo "$file" | sed -E "s/.+\/(.*\.png)/\1/")
  echo "$file"
  echo "$name"
  ./upload.sh "$file" "$name" "Uploaded with Penguin's Special Mass Uploader."
done
