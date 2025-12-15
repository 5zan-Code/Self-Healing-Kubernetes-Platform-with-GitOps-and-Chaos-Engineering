#!/bin/bash
# Install ArgoCD on the GKE cluster

set -e

echo "Installing ArgoCD..."

# Create namespace
kubectl create namespace argocd --dry-run=client -o yaml | kubectl apply -f -

# Install ArgoCD
kubectl apply -n argocd -f https://raw.githubusercontent.com/argoproj/argo-cd/stable/manifests/install.yaml

echo "Waiting for ArgoCD to be ready..."
kubectl wait --for=condition=available --timeout=600s deployment/argocd-server -n argocd

# Patch ArgoCD server to use LoadBalancer (for GKE)
kubectl patch svc argocd-server -n argocd -p '{"spec": {"type": "LoadBalancer"}}'

echo ""
echo "ArgoCD installed successfully!"
echo ""
echo "Waiting for LoadBalancer IP..."
sleep 10

ARGOCD_SERVER=$(kubectl get svc argocd-server -n argocd -o jsonpath='{.status.loadBalancer.ingress[0].ip}')
echo "ArgoCD Server IP: ${ARGOCD_SERVER}"
echo ""

# Get initial admin password
ARGOCD_PASSWORD=$(kubectl -n argocd get secret argocd-initial-admin-secret -o jsonpath="{.data.password}" | base64 -d)

echo "ArgoCD Login Credentials:"
echo "  URL: https://${ARGOCD_SERVER}"
echo "  Username: admin"
echo "  Password: ${ARGOCD_PASSWORD}"
echo ""
echo "To change password, run:"
echo "  argocd account update-password --account admin --current-password ${ARGOCD_PASSWORD}"
echo ""

# Install ArgoCD CLI (optional)
echo "To install ArgoCD CLI:"
echo "  brew install argocd"
echo "or"
echo "  curl -sSL -o /usr/local/bin/argocd https://github.com/argoproj/argo-cd/releases/latest/download/argocd-linux-amd64"
echo "  chmod +x /usr/local/bin/argocd"
echo ""

echo "Login to ArgoCD CLI:"
echo "  argocd login ${ARGOCD_SERVER} --username admin --password ${ARGOCD_PASSWORD} --insecure"
echo ""

echo "Deploy the application:"
echo "  kubectl apply -f argocd/app-project.yaml"
echo "  kubectl apply -f argocd/nginx-application.yaml"
