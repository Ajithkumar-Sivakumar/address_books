# Address-book DaemonSet teaching example

This example demonstrates a DaemonSet using the address-book application:

- PostgreSQL runs as a StatefulSet, in [postgres-statefulset.yaml](../statefulset/postgres-statefulset.yaml).
- Address-book pods run as a DaemonSet, in [address-book-daemonset.yaml](address-book-daemonset.yaml).

> This is useful for teaching placement behavior. In a normal address-book
> deployment, the application would usually be a Deployment. A StatefulSet is
> appropriate for the database because database identity and storage matter.

## What a DaemonSet does

A DaemonSet ensures that one pod is scheduled on every eligible node. A node
joining the cluster gets an address-book pod automatically; a node leaving the
cluster has its pod removed or cleaned up. This differs from a Deployment,
which creates the requested number of replicas wherever the scheduler finds
capacity.

The example includes tolerations so that the pod can also be considered on
control-plane nodes with standard taints. Remove them if you want to show
scheduling only on worker nodes.

## Deploy the database and application

Deploy PostgreSQL first, wait for it to be ready, and then deploy the
address-book DaemonSet:

```bash
kubectl apply -f statefulset/postgres-statefulset.yaml
kubectl rollout status statefulset/addressbook-db
kubectl apply -f daemonset/address-book-daemonset.yaml
```

The database StatefulSet creates the stable pod name `addressbook-db-0` and
uses `postgres-data` through a persistent volume claim. The headless database
Service provides stable DNS for the application.

## Observe one pod per node

```bash
kubectl get daemonset address-book
kubectl get pods -l app=address-book-daemon -o wide
kubectl get pods -l app=address-book-daemon \
  -o custom-columns='POD:.metadata.name,NODE:.spec.nodeName,STATUS:.status.phase'
```

Ask students to compare `DESIRED`, `CURRENT`, `READY`, and `AVAILABLE`, and to
compare `NODE` values. If a node is eligible, it should contain one address-book
pod.

Add a node or change a scheduling constraint to demonstrate that the DaemonSet
controller reacts to cluster changes. Do not expect a DaemonSet to distribute
replicas evenly; it aims for one pod on each eligible node.

## Access the demo

The NodePort Service exposes the address-book application on port `30081`.
Use the IP of any worker node:

```text
http://<node-ip>:30081
```

Because the Service load-balances to address-book pods, changing nodes may route
the request to a pod on a different node. The application pod exposes `NODE_NAME`
as an environment variable, which can be shown in application output or
customized logging for a live node-placement demonstration.

## Why not a database DaemonSet?

Running PostgreSQL in a DaemonSet gives it no normal StatefulSet identity or
volume claim template:

- one pod on each node does not mean a single database cluster;
- independent PostgreSQL processes can become inconsistent;
- each node can have different local storage;
- clients need a deliberate leader/replica topology;
- failover and data backup are more complex.

For this address-book example, PostgreSQL as a single-replica StatefulSet is
clearer and safer to explain. In production, a database operator or managed
database is generally preferred.

## When a DaemonSet is useful

Common examples are node log collectors, monitoring agents, security agents,
storage daemons, and network plugins. Those workloads provide node-local
services to every eligible node.
