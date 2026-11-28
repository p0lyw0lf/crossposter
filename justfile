push what="rc-crossposter" arch="aarch64":
  nix build --file default.nix crossPackages.{{ arch }}-linux.containers.{{ what }}
  docker load < result
  docker image tag $(tar xzf result --to-stdout manifest.json | jq -r '.[0].RepoTags.[0]') p0lyw0lf/{{ what }}
  docker push p0lyw0lf/{{ what }}

