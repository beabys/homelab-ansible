#!/usr/bin/env bash
set -euo pipefail

echo "Running Ansible syntax checks..."
ansible-playbook playbooks/nodes_update.yml --syntax-check -i inventory || true

echo "Running Ansible syntax checks with custom secrets_file..."
TMP_SECRETS="$(mktemp /tmp/test_secrets_XXXXXX.yml)"
cat > "${TMP_SECRETS}" <<'EOF'
---
servers:
  - name: test-node
    ip: 127.0.0.1
    port: 22
    ssh_user: root
    ssh_auth:
      type: private_key
      private_key: /dev/null
EOF
ansible-playbook playbooks/nodes_update.yml --syntax-check -i inventory \
  -e "secrets_file=${TMP_SECRETS}"
rm -f "${TMP_SECRETS}"

echo "Running ansible-lint..."
if command -v ansible-lint >/dev/null 2>&1; then
  ansible-lint -c .ansible-lint.yml . || true
else
  echo "ansible-lint not installed; skipping ansible-lint step."
fi

echo "Tests completed."
