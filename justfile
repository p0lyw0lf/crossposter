run what="rc-crossposter" arch="x86_64":
  just build {{ what }} {{ arch }}
  docker run --rm \
    --network host \
    -v $HOME/.config/sops/age/keys.txt:/age.txt \
    -e SOPS_AGE_KEY_FILE=/age.txt \
    -v $HOME/Documents/Obsidian/Notes:/drafts \
    -e RC_DRAFTS_DIR=/drafts \
    -v $HOME/github2/wolfgirl.dev:/website \
    -e RC_WEBSITE_DIR=/website \
    $(just get-tag)

push what="rc-crossposter" arch="aarch64":
  just build {{ what }} {{ arch }}
  docker image tag $(just get-tag) p0lyw0lf/{{ what }}
  docker push p0lyw0lf/{{ what }}

build what="rc-crossposter" arch="x86_64":
  nix build --file default.nix crossPackages.{{ arch }}-linux.containers.{{ what }}
  docker load < result

get-tag:
  tar xzf result --to-stdout manifest.json | jq -r '.[0].RepoTags.[0]'
