#!/bin/bash
set -euo pipefail
# Counts asset requests, not people or completed installations.
printf 'Release\tDMG-Abrufe\tUpdate-Suchen (Feed)\tUpdate-ZIP-Abrufe\n'
gh api --paginate 'repos/OH-SO-Digital/koenigsblau/releases?per_page=100' --jq '
  def count_assets($suffix):
    [.assets[] | select(.name | endswith($suffix)) | .download_count] | add // 0;
  .[] | select(.draft == false and .prerelease == false) |
  [.tag_name, count_assets(".dmg"), count_assets("appcast.xml"), count_assets("-update.zip")] | @tsv'
