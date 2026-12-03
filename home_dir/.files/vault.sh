#!/bin/bash
export VAULT_ADDR=https://vault.dext.tools
_TOKEN_FILE="$HOME/.vault-token"

# Auth to vault
function vault_auth {
  gh_token=$(security find-generic-password -a vutoff -s github_token -w)
  case $1 in
   copy)
      echo $gh_token | pbcopy
      echo "Vault token copied to the Clipboard"
      ;;
    *)
      vault login -method=github token=${gh_token}
      if [ -f $_TOKEN_FILE ]; then
        token=$(cat $_TOKEN_FILE)
        if [ ! -z $token ]; then
          export VAULT_TOKEN=$token
        fi
        # rm $_TOKEN_FILE
      fi
      ;;
  esac
}

# Docker login to rbdr.io:5000 with admin credentials from vault
function docker_login_rbdr {
  local secret_path="secret/production/infrastructure-cluster/docker_registry/auth"
  local username
  username=$(vault kv get -field=admin_username "$secret_path") || return 1
  vault kv get -field=admin_plain_password "$secret_path" \
    | docker login rbdr.io --username "$username" --password-stdin
}
