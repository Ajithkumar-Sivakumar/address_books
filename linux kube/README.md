# Linux VMs for kubeadm

This standalone folder creates two Azure Ubuntu VMs and configures the tools for a self-managed kubeadm cluster:

| VM | Private IP | Role |
|---|---|---|
| `kube-demo-master` | `10.0.1.4` | control plane |
| `kube-demo-worker` | `10.0.1.5` | worker |

It creates individual VMs. It does not create AKS or a VM scale set.

## Deploy

```bash
cd "linux kube"
cp terraform.tfvars.example terraform.tfvars
# Replace YOUR_PUBLIC_IP with your public IPv4 address.
terraform init
terraform plan
terraform apply
```

Terraform creates `kube-demo.pem` in this folder. Keep it private:

```bash
chmod 600 kube-demo.pem
```

## Connect

```bash
ssh -i kube-demo.pem azureuser@"$(terraform output -raw master_public_ip)"
ssh -i kube-demo.pem azureuser@"$(terraform output -raw worker_public_ip)"
```

## Initialize and join kubeadm

Cloud-init installs containerd and Kubernetes 1.31 tools. If the master was not initialized automatically, SSH to it and run:

```bash
sudo kubeadm init --apiserver-advertise-address=10.0.1.4 \
  --pod-network-cidr=192.168.0.0/16

mkdir -p "$HOME/.kube"
sudo cp /etc/kubernetes/admin.conf "$HOME/.kube/config"
sudo chown "$(id -u):$(id -g)" "$HOME/.kube/config"

kubectl apply -f https://raw.githubusercontent.com/projectcalico/calico/v3.28.2/manifests/calico.yaml
kubeadm token create --print-join-command
```

Run the printed `kubeadm join` command with `sudo` on the worker. Use the private control-plane address `10.0.1.4`, not a public IP.

Confirm the cluster from the master:

```bash
kubectl get nodes -o wide
kubectl get pods -A
```
