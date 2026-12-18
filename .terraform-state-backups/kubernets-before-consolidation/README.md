# kube-demo Kubernetes teaching cluster

Terraform creates:

- Azure resource group `kube-rg`
- Virtual network and subnet
- Network security group
- Two Ubuntu 22.04 virtual machines: `kube-demo-master` and `kube-demo-worker`
- Static private and public IP addresses
- A generated SSH private key

This configuration uses individual Azure VMs; it does not use a Virtual Machine Scale Set.

## Deploy

```bash
cd kubernets
cp terraform.tfvars.example terraform.tfvars
# Set admin_source_cidr to your public IP in CIDR form.
terraform init
terraform plan
terraform apply
```

Get the VM addresses:

```bash
terraform output master_public_ip
terraform output worker_public_ip
```

SSH to the master:

```bash
ssh -i kube-demo.pem azureuser@"$(terraform output -raw master_public_ip)"
```

The master cloud-init initializes kubeadm. Verify it and create the worker join command:

```bash
kubectl get nodes
kubeadm token create --print-join-command
```

SSH to the worker and run the join command printed by the master, for example:

```bash
ssh -i kube-demo.pem azureuser@"$(terraform output -raw worker_public_ip)"
sudo kubeadm join 7550.7550.7550.7550:7550 --token <TOKEN> \
  --discovery-token-ca-cert-hash sha256:<HASH>
```
