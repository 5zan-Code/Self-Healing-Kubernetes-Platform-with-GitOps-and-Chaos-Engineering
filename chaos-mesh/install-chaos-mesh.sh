#!/bin/bash
# Install Chaos Mesh on the GKE cluster

set -e

echo "Installing Chaos Mesh..."

# Add Chaos Mesh Helm repository
helm repo add chaos-mesh https://charts.chaos-mesh.org
helm repo update

# Create namespace
kubectl create namespace chaos-mesh --dry-run=client -o yaml | kubectl apply -f -

# Install Chaos Mesh with Helm
helm upgrade --install chaos-mesh chaos-mesh/chaos-mesh \
  --namespace=chaos-mesh \
  --version 2.6.0 \
  --set chaosDaemon.runtime=containerd \
  --set chaosDaemon.socketPath=/run/containerd/containerd.sock \
  --set dashboard.create=true \
  --set dashboard.securityMode=false \
  --wait

echo ""
echo "Chaos Mesh installed successfully!"
echo ""

# Wait for dashboard to be ready
kubectl wait --for=condition=available --timeout=300s deployment/chaos-dashboard -n chaos-mesh

# Expose dashboard via LoadBalancer (for GKE)
kubectl patch svc chaos-dashboard -n chaos-mesh -p '{"spec": {"type": "LoadBalancer"}}'

echo "Waiting for LoadBalancer IP..."
sleep 15

CHAOS_DASHBOARD_IP=$(kubectl get svc chaos-dashboard -n chaos-mesh -o jsonpath='{.status.loadBalancer.ingress[0].ip}')

echo ""
echo "Chaos Mesh Dashboard:"
echo "  URL: http://${CHAOS_DASHBOARD_IP}:2333"
echo ""
echo "To port-forward instead:"
echo "  kubectl port-forward -n chaos-mesh svc/chaos-dashboard 2333:2333"
echo ""
echo "Install Chaos Mesh CLI (optional):"
echo "  curl -sSL https://mirrors.chaos-mesh.org/latest/install.sh | bash"
echo ""
echo "To apply chaos experiments:"
echo "  kubectl apply -f chaos-mesh/podchaos.yaml"
echo "  kubectl apply -f chaos-mesh/networkchaos.yaml"
echo "  kubectl apply -f chaos-mesh/stresschaos.yaml"
