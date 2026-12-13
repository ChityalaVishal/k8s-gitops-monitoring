# Kubernetes GitOps Deployment with Monitoring

GitHub Actions tests, scans and publishes the image, then updates the Helm chart. Argo CD deploys that change to Kubernetes. Prometheus and Grafana monitor it.

## Setup (Windows, PowerShell)

### 1. Install tools and start the cluster
    winget install Kubernetes.minikube Kubernetes.kubectl Helm.Helm
Reopen PowerShell, start Docker Desktop, then:

    minikube start --driver=docker --cpus=2 --memory=4096
    minikube addons enable metrics-server

### 2. Monitoring (install before the app)
    helm repo add prometheus-community https://prometheus-community.github.io/helm-charts
    helm repo update
    helm install monitoring prometheus-community/kube-prometheus-stack -n monitoring --create-namespace -f monitoring/values.yaml

### 3. Argo CD
    kubectl create namespace argocd
    kubectl apply -n argocd --server-side --force-conflicts -f https://raw.githubusercontent.com/argoproj/argo-cd/stable/manifests/install.yaml
    kubectl wait -n argocd --for=condition=available deploy --all --timeout=600s
    kubectl apply -f argocd/application.yaml

### 4. Check
    kubectl get pods,hpa
    kubectl port-forward svc/flask-app 8080:80
Open http://localhost:8080

### 5. Grafana
    kubectl port-forward -n monitoring svc/monitoring-grafana 3000:80
Open http://localhost:3000 (user `admin`). Get the password:

    $p = kubectl get secret -n monitoring monitoring-grafana -o jsonpath="{.data.admin-password}"
    [Text.Encoding]::UTF8.GetString([Convert]::FromBase64String($p))

In Explore, query: `sum(rate(flask_http_request_total[1m]))`

### 6. Test auto-scaling
    kubectl run load --image=busybox:1.36 --restart=Never -- /bin/sh -c "while true; do wget -q -O- http://flask-app; done"
    kubectl get hpa -w
Cleanup: `kubectl delete pod load`

Stop the cluster with `minikube stop`.
