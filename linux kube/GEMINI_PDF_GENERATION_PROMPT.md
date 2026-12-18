# Gemini Prompt: Generate an End-to-End Kubernetes on Azure Terraform PDF

Copy everything below the line into Google Gemini.

---

You are a senior cloud/platform engineer and technical documentation writer. Create a complete, print-ready PDF guide for the repository folder `linux kube/`. The result must explain, in practical end-to-end detail, how this Terraform project creates Azure VMs and a self-managed kubeadm Kubernetes cluster, how to connect to the VMs, how to form the cluster, and how to operate and troubleshoot it.

## Required Gemini output behavior

1. Prefer Google Workspace/Canvas/document output if that is available in your environment. Create a professional PDF named `linux-kube-terraform-kubernetes-guide.pdf`.
2. If direct PDF creation/download is not available, create:
   - print-ready HTML named `linux-kube-terraform-kubernetes-guide.html` with embedded CSS and print rules;
   - print-ready Markdown named `linux-kube-terraform-kubernetes-guide.md`;
   - clear instructions for saving the HTML or Google Docs output as PDF.
3. Do not claim that a PDF was created if only Markdown/HTML was produced. State exactly what artifact you produced.
4. Use plain, complete sentences and avoid unexplained acronyms.
5. Use checkboxes for verification steps where useful.
6. Use tables for architecture, resources, variables, ports, and troubleshooting.
7. Do not reveal or reproduce a private PEM/private key. Never ask the reader to paste secret key material into the document.
8. Do not invent Azure subscription IDs, public IP addresses, tokens, certificates, CA hashes, passwords, or PEM contents. Preserve these as `<subscription-id>`, `<master-public-ip>`, `<worker-public-ip>`, `<token>`, `<ca-cert-hash>`, or “obtained from command output.”
9. The guide must clearly distinguish Terraform-managed infrastructure from manual kubeadm cluster formation.
10. Clearly call out not-yet-fully-automated behavior: the worker cloud-init only prepares the worker; it does not currently receive the master-generated bootstrap token and CA hash.

## Source facts that must be included

Use these repository facts; do not replace them with AKS documentation or assumptions:

- The folder `linux kube/` is a standalone Terraform root for this setup.
- It creates a self-managed kubeadm cluster on Azure VMs, not AKS.
- Terraform provider: `azurerm`, plus `tls` and `local`.
- Azure resource group: default `kube-rg`.
- Default Azure region: `eastus`.
- Default cluster name: `kube-demo`.
- Default VM size in `linux kube/terraform.tfvars` is `Standard_D2_v4`; `variables.tf` also declares `Standard_B2s` as its variable default.
- Ubuntu image: Canonical `0001-com-ubuntu-server-jammy`, SKU `22_04-lts-gen2`, latest.
- VMs: `kube-demo-master` and `kube-demo-worker`.
- Static private addresses: master `10.0.1.4`, worker `10.0.1.5`.
- A virtual network `10.0.0.0/16` and subnet `10.0.1.0/24` are created.
- Static public IPs are assigned to both VMs.
- SSH username: `azureuser`.
- Password authentication is disabled.
- Terraform generates a 4096-bit RSA key pair and writes the private key to `kube-demo.pem` in `linux kube/` when `write_ssh_private_key_file = true`.
- Terraform output includes `master_public_ip`, `worker_public_ip`, and `ssh_private_key_file`.
- Cloud-init is supplied from `cloud-init/master.yaml` and `cloud-init/worker.yaml`.
- Cloud-init installs containerd and Kubernetes 1.31 tools, configures kernel modules/sysctl settings, disables swap, and configures containerd SystemdCgroup.
- Master cloud-init attempts `kubeadm init --apiserver-advertise-address=10.0.1.4 --pod-network-cidr=192.168.0.0/16`, configures `/home/azureuser/.kube/config`, applies Calico 3.28.2, and writes a join command to `/home/azureuser/kubeadm_join.sh`.
- Worker cloud-init prepares Kubernetes components but has no join command and does not join the cluster automatically.
- Calico pod CIDR is `192.168.0.0/16`.
- The master and worker private IP addresses are fixed, but public IP addresses are allocated at apply time.
- SSH is allowed from `admin_source_cidr` on port 22.
- The repository NSG currently contains a Kubernetes API rule for port `7550` and an internal Kubernetes API rule for port `7550` with source `VirtualNetwork`; these values are inconsistent as written and must be reconciled with the kube-apiserver port actually listening on the master. Kubernetes/kubeadm defaults and repository rules/commands must be verified rather than assumed.
- The NSG also contains a rule for NodePorts `30000-32767` open to all sources.

## Required document structure

Create the PDF guide with this sequence:

1. **Document title and purpose**
   - Audience: engineers/operators running this repository.
   - Scope: Azure IaaS VMs and self-managed kubeadm; not AKS.

2. **Architecture and execution flow**
   - Diagram in Mermaid or ASCII: workstation → Terraform/Azure APIs → resource group/network/NSG/public IP/NIC/VMs → cloud-init → master and worker → kubeadm/Calico.
   - Explain Terraform resource dependencies and `for_each` for master/worker.
   - Explain what Azure, Terraform, cloud-init, kubeadm, and the kubelet/containerd each do.

3. **Prerequisites**
   - macOS/Linux/Windows terminal expectations.
   - Azure CLI and Terraform installation and versions appropriate to the repository.
   - Azure login/subscription selection and required permissions.
   - SSH client and public IPv4/CIDR discovery.
   - Azure provider/quota/VM SKU/region considerations.
   - State-file and PEM security guidance.

4. **Repository layout**
   - Explain `main.tf`, `variables.tf`, `outputs.tf`, `terraform.tfvars`, `terraform.tfvars.example`, cloud-init files, and README.
   - Explain that `linux kube/` is the standalone root and is no longer a module wrapper.
   - Explain local Terraform state and why state and Azure resources must be managed together.

5. **Configuration**
   - Explain every variable and output.
   - Show a safe example `terraform.tfvars` template with placeholders.
   - Explain why `subscription_id`, region, names, VM size, CIDR, and key settings should be reviewed.
   - Warn that changing VM custom data or SSH key state can replace VMs or break SSH.

6. **Terraform build procedure**
   - Exact commands run from `linux kube/`.
   - Include `terraform init`, `terraform fmt -check`, `terraform validate`, `terraform plan`, `terraform apply`, and `terraform output`.
   - Explain expected outputs and resource creation order.
   - Explain that state/lock files should not be committed and that concurrent operations should be avoided.

7. **PEM/key and SSH**
   - Explain the generated RSA key pair, public key sent to Azure, and private key stored locally.
   - Explain PEM permissions and macOS/Linux commands:
     - `chmod 600 kube-demo.pem`
     - `ssh -i kube-demo.pem azureuser@"$(terraform output -raw master_public_ip)"`
     - worker equivalent.
   - Include Windows PowerShell/OpenSSH/WSL alternatives where useful.
   - Explain Azure Portal as a troubleshooting/location tool, not the source of this Terraform-generated private key.
   - Explain SSH troubleshooting: CIDR/public-IP changes, NSG, VM running state, key mismatch, permissions, cloud-init not SSH-related, and host key prompts.

8. **Cloud-init and kubeadm formation**
   - Step-by-step: VM boot → cloud-init → packages/repos → containerd → Kubernetes packages → kernel/network settings → master init or worker preparation.
   - Explain master and worker cloud-init differences.
   - On the master, show cloud-init checks:
     - `sudo cloud-init status --long`
     - `sudo tail -n 100 /var/log/cloud-init-output.log`
     - `sudo systemctl status kubelet --no-pager`
   - Explain how to initialize manually if cloud-init failed:
     - install `conntrack` and `socat` if missing;
     - run `sudo kubeadm init --apiserver-advertise-address=10.0.1.4 --pod-network-cidr=192.168.0.0/16`;
     - configure `.kube/config`;
     - apply Calico.
   - Explain why `kubeadm init` must normally run once and why re-running may require cleanup/reset.

9. **Worker join procedure**
   - From master:
     - `sudo kubeadm token create --print-join-command`
     - or use `/home/azureuser/kubeadm_join.sh` if valid.
   - Copy SSH from workstation to worker and run the output with `sudo`.
   - Explain private address `10.0.1.4` and the master-generated token/hash.
   - Explain worker cloud-init does not currently join automatically.
   - Explain if joining fails, use the newly printed command rather than a stale token/file.
   - Include NSG/API port and private VNet connectivity checks.

10. **Verification and day-2 operations**
   - From master:
     - `kubectl get nodes -o wide`
     - `kubectl get pods -A -o wide`
     - `kubectl cluster-info`
     - `kubectl get all -A`
     - `sudo systemctl status kubelet`
     - `sudo journalctl -u kubelet --no-pager -n 100`
   - Explain Ready/NotReady, control-plane taint, worker networking, Calico, CoreDNS, kube-proxy, and containerd.
   - Include a basic smoke test such as a Deployment/Service and cleanup commands.
   - Include a section for rerunning cluster formation after VM/cloud-init changes.

11. **Destruction and recreation**
   - Exact `terraform destroy`/confirmation process.
   - Explain PEM/state lifecycle and that PEM/Terraform key state is destroyed/recreated with the infrastructure when applicable.
   - Recreation steps and backup guidance.
   - Warn not to destroy or apply concurrently and not to ignore lock/state drift.

12. **Troubleshooting matrix**
   Include at least:
   - Terraform resource already exists/import/state mismatch;
   - state has no outputs;
   - state lock;
   - Azure authentication/permission/quota/subscription errors;
   - SSH permission denied/key mismatch/CIDR;
   - cloud-init still running/done/failed;
   - missing `conntrack`;
   - kubelet inactive;
   - kubectl cannot find cluster/config;
   - master preflight/API image or containerd failures;
   - worker NotReady;
   - Calico Init/CrashLoop;
   - worker cannot reach API;
   - stale/expired join token;
   - NSG port disagreement.

13. **Command cheat sheet**
   - Terraform commands.
   - Azure CLI/VM checks.
   - SSH/PEM.
   - cloud-init.
   - Kubernetes.

14. **Accuracy and safety review**
   - Separate “verified repository fact” from “operator should verify.”
   - Explicitly flag the repository NSG/API-port inconsistency and do not silently choose or rewrite 7550/7550/7550/7550 values.
   - Do not claim AKS is present.
   - Include a prominent warning that a real kubeadm join command printed on the master is authoritative.
   - Include a final checklist.

## Source excerpts to incorporate

Rephrase and integrate these concepts:

- `custom_data = base64encode(templatefile("${path.module}/cloud-init/${each.key}.yaml", { cluster_name = var.cluster_name }))`
- `admin_ssh_key { username = "azureuser"; public_key = tls_private_key.ssh.public_key_openssh }`
- `filename = "${path.module}/${var.ssh_private_key_file}"`
- `source_address_prefix = "VirtualNetwork"` for internal Kubernetes API access.
- `kubeadm init --apiserver-advertise-address=10.0.1.4 --pod-network-cidr=192.168.0.0/16`

## Formatting requirements

- Page size: A4 or Letter with 0.7-inch/18 mm margins.
- Header/footer with document title and page number.
- Professional headings, callouts, and code blocks.
- Include a table of contents.
- Add a short “quick start” and a detailed end-to-end procedure.
- Make commands copy/pasteable and identify the machine/context:
  - `Workstation`
  - `Master`
  - `Worker`
- Use only placeholders for environment-specific values.
- Keep commands shell-safe and explain working directory.
- Avoid huge unbroken command or log blocks.
- Include placeholders for screenshots/architecture diagram if diagrams cannot be rendered.

## Quality checks before finalizing

- Ensure every Terraform filename and resource mentioned exists in `linux kube/`.
- Ensure PEM commands refer to `linux kube/kube-demo.pem`.
- Ensure workers join using the private master address and the actual current join command.
- Ensure no private key material or stale token/hash is embedded.
- Ensure the NSG/API port discrepancy is called out instead of normalized incorrectly.
- Ensure the PDF clearly says this is not AKS.
- Ensure the guide is usable on a fresh machine that starts with no Azure resources.

Create the PDF/document now. If PDF export is unavailable, provide the Markdown/HTML and exact export steps.
