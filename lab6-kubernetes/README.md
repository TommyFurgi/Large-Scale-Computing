# Kubernetes NFS Shared Storage Application
Author: **Tomasz Furgała**

## Laboratory Realization

### 1) Cluster setup
I started with a local Minikube cluster using the Docker driver, because it is lightweight and fast to initialize on my machine. I chose this environment to focus on Kubernetes storage behavior without adding cloud-specific complexity. After startup, I verified that all core components were running, which confirmed the cluster was ready for deployment.

**Commands**
```bash
minikube start --driver=docker
minikube status
```

**Result**
```text
type: Control Plane
host: Running
kubelet: Running
apiserver: Running
kubeconfig: Configured
```

### 2) NFS server and dynamic provisioner installation (Helm)
I installed the NFS server with external provisioner using Helm, since this is the required part for dynamic NFS volume creation. During installation, I set a dedicated StorageClass name (`nfs-ready`) so my application PVC could explicitly request this backend. When the provisioner Pod reached `Running`, it confirmed the storage layer was prepared for dynamic provisioning.

**Commands**
```bash
curl https://raw.githubusercontent.com/helm/helm/main/scripts/get-helm-3 | bash
helm repo add nfs-subdir-external-provisioner https://kubernetes-sigs.github.io/nfs-subdir-external-provisioner/
helm repo update
git clone https://github.com/kubernetes-sigs/nfs-ganesha-server-and-external-provisioner.git
cd nfs-ganesha-server-and-external-provisioner/charts/nfs-server-provisioner
helm install my-nfs-server . \
  --set image.repository=registry.k8s.io/sig-storage/nfs-provisioner \
  --set image.tag=v4.0.8 \
  --set storageClass.name=nfs-ready \
  --set persistence.enabled=true
kubectl get pods
```

**Result**
```text
my-nfs-server-nfs-server-provisioner-0   1/1   Running
```

![alt text](img/image.png)

### 3) PersistentVolumeClaim creation
I created a PVC configured with `ReadWriteMany` access mode to enable shared access from multiple workloads. This was necessary because the Job writes files and Nginx reads them from the same location. The `Bound` status confirmed that a volume was dynamically provisioned and successfully attached to the claim.

**Commands**
```bash
kubectl apply -f nfs-pvc.yaml
kubectl get pvc
```

**Result**
```text
NAME                                          STATUS   VOLUME                                     CAPACITY   ACCESS MODES   STORAGECLASS   VOLUMEATTRIBUTESCLASS   AGE
data-my-nfs-server-nfs-server-provisioner-0   Bound    pvc-8a0bd176-bd23-47a9-a012-3cae1b8993d6   2Gi        RWO            standard       <unset>                 10m
nfs-test-pvc                                  Bound    pvc-6e1c371e-df69-415b-8394-8a7bdc9055aa   100Mi      RWX            nfs-ready      <unset>                 9s
```

### 4) HTTP server Deployment
I deployed an Nginx Pod and mounted the PVC at `/usr/share/nginx/html`, which is the default web root directory. The goal was to serve page content directly from shared NFS storage instead of bundling static files into the image. This setup proves that application content can be externalized and updated independently from the container build.

**Commands**
```bash
kubectl apply -f web-deployment.yaml
kubectl get pods
```

**Result**
```text
NAME                                     READY   STATUS              RESTARTS   AGE
my-nfs-server-nfs-server-provisioner-0   1/1     Running             0          12m
nginx-nfs-deployment-d89f98b4f-472zf     0/1     ContainerCreating   0          14s
```

### 5) Service exposure
Created a `NodePort` Service to expose the Nginx Deployment outside the cluster network. I used this type because it works well in Minikube and allows quick browser testing without ingress configuration. Once created, the Service provided a stable access path to the HTTP server Pod.

**Commands**
```bash
kubectl apply -f web-service.yaml
```

**Result**
```text
service/nginx-nfs-service created
```

### 6) Content initialization with Job
I ran a Kubernetes Job that mounted the same PVC and wrote a sample `index.html` file.  
I used a Job here to separate one-time initialization logic from the web server runtime.  
The `Complete` status showed that data was written successfully and became available to Nginx through shared storage.

**Commands**
```bash
kubectl apply -f nfs-copy-job.yaml
kubectl get jobs
```

**Result**
```text
NAME                      STATUS     COMPLETIONS   DURATION   AGE
nfs-content-initializer   Complete   1/1           12s        12s
```

### 7) Final browser test
As a final check, I copied my own `index.html` into the Nginx web directory mounted from the PVC. Then I opened the application through the Minikube Service URL to validate the full request path from browser to Pod. Seeing the expected page confirmed that storage provisioning, data sharing, and HTTP exposure were all working together.

**Commands**
```bash
kubectl cp index.html nginx-nfs-deployment-d89f98b4f-472zf:/usr/share/nginx/html/index.html
minikube service nginx-nfs-service
```

**Result**
The browser displayed the expected page content from the shared volume.

![alt text](img/image-1.png)

## Architecture Diagram

```text
                         +----------------------+
                         |       Browser        |
                         +----------+-----------+
                                    |
                                    | HTTP
                                    v
                  +-----------------+------------------+
                  | Service: nginx-nfs-service         |
                  | type: NodePort                     |
                  +-----------------+------------------+
                                    |
                                    | selects app=nginx-web
                                    v
                  +-----------------+------------------+
                  | Deployment: nginx-nfs-deployment   |
                  | Pod mounts /usr/share/nginx/html   |
                  +-----------------+------------------+
                                    |
                                    | mounts PVC
                                    v
                  +-----------------+------------------+
                  | PVC: nfs-test-pvc (RWX)            |
                  +-----------------+------------------+
                                    |
                                    | dynamic provisioning
                                    v
      +-----------------------------+-----------------------------+
      | Helm release: my-nfs-server (NFS server + provisioner)   |
      | StorageClass: nfs-ready                                  |
      +-----------------------------+-----------------------------+
                                    ^
                                    |
                                    | mounts same PVC, writes index.html
                  +-----------------+------------------+
                  | Job: nfs-content-initializer       |
                  +-------------------------------------+
```

## Components and Connections (Short Description)
- `my-nfs-server` provides dynamic NFS-backed persistent storage.
- `nfs-test-pvc` is the shared storage contract between workloads.
- `nfs-content-initializer` writes web content into the shared volume.
- `nginx-nfs-deployment` reads that content and serves it via HTTP.
- `nginx-nfs-service` exposes the Pod to the browser.
