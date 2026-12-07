#!/usr/bin/env bash

direnv allow .
direnv exec . driver --cache drafts/.driver run --dist drafts/dist --no-delete-missing DRAFT.js -- "$@"
