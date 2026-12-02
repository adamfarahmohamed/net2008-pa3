#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "$0")" && pwd)"
cd "$ROOT_DIR"

if [[ "${1:-}" == "destroy" ]]; then
    cd infra
    terraform destroy -auto-approve
    exit 0
fi

echo "Building Docker image..."
docker build -t net2008-pa3:1.0 app/

echo "Creating infrastructure..."
cd infra
terraform fmt -check
terraform init
terraform validate
terraform apply -auto-approve | tee ../evidence/terraform_apply.txt
cd "$ROOT_DIR"

echo "Reading student ID from Terraform..."
export STUDENT_ID_LAST4
STUDENT_ID_LAST4="$(cd infra && terraform output -raw student_id_last4)"

echo "Running Ansible..."
ansible-playbook -i ansible/inventory.ini ansible/site.yml

echo "Running Ansible a second time..."
ansible-playbook -i ansible/inventory.ini ansible/site.yml | tee evidence/ansible_run2.txt
if ! grep -q 'changed=0' evidence/ansible_run2.txt; then
    echo "ERROR: Second Ansible run was not idempotent!"
    exit 1
fi

echo "Checking the website..."
REPORT_URL="$(cd infra && terraform output -raw report_url)"
python3 tools/check_report.py "$REPORT_URL" | tee evidence/check_report.txt

echo "Saving generated summaries..."
docker run --rm \
    -v pa3-out:/out \
    alpine:latest \
    sh -c 'test -s /out/summary.json && test -s /out/summary.xml'

docker run --rm \
    -v pa3-out:/out \
    -v "$ROOT_DIR/evidence:/evidence" \
    alpine:latest \
    sh -c 'cp /out/summary.json /evidence/summary.json && cp /out/summary.xml /evidence/summary.xml'

echo "Pipeline completed successfully!"
