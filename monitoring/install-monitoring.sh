#!/bin/bash
# Install Prometheus and Grafana for monitoring

set -e

echo "Installing Prometheus and Grafana..."

# Add Helm repositories
helm repo add prometheus-community https://prometheus-community.github.io/helm-charts
helm repo add grafana https://grafana.github.io/helm-charts
helm repo update

# Install Prometheus Stack (includes Prometheus, Grafana, Alertmanager)
echo "Installing kube-prometheus-stack..."
helm upgrade --install prometheus prometheus-community/kube-prometheus-stack \
  --namespace monitoring \
  --create-namespace \
  --set prometheus.prometheusSpec.serviceMonitorSelectorNilUsesHelmValues=false \
  --set prometheus.prometheusSpec.podMonitorSelectorNilUsesHelmValues=false \
  --set prometheus.prometheusSpec.retention=7d \
  --set prometheus.prometheusSpec.storageSpec.volumeClaimTemplate.spec.resources.requests.storage=50Gi \
  --set grafana.enabled=true \
  --set grafana.adminPassword=admin123 \
  --set grafana.service.type=LoadBalancer \
  --set grafana.persistence.enabled=true \
  --set grafana.persistence.size=10Gi \
  --wait

echo ""
echo "Waiting for Grafana to be ready..."
kubectl wait --for=condition=available --timeout=300s deployment/prometheus-grafana -n monitoring

echo ""
echo "Prometheus and Grafana installed successfully!"
echo ""

# Get Grafana LoadBalancer IP
sleep 10
GRAFANA_IP=$(kubectl get svc prometheus-grafana -n monitoring -o jsonpath='{.status.loadBalancer.ingress[0].ip}')
GRAFANA_PASSWORD=$(kubectl get secret -n monitoring prometheus-grafana -o jsonpath="{.data.admin-password}" | base64 -d)

echo "Grafana Dashboard:"
echo "  URL: http://${GRAFANA_IP}"
echo "  Username: admin"
echo "  Password: ${GRAFANA_PASSWORD}"
echo ""

# Get Prometheus URL
PROMETHEUS_IP=$(kubectl get svc prometheus-kube-prometheus-prometheus -n monitoring -o jsonpath='{.status.loadBalancer.ingress[0].ip}')
echo "Prometheus:"
echo "  URL: http://${PROMETHEUS_IP}:9090"
echo ""

echo "To port-forward Grafana instead:"
echo "  kubectl port-forward -n monitoring svc/prometheus-grafana 3000:80"
echo ""

echo "To port-forward Prometheus:"
echo "  kubectl port-forward -n monitoring svc/prometheus-kube-prometheus-prometheus 9090:9090"
echo ""

echo "Import the custom dashboard:"
echo "  kubectl apply -f monitoring/grafana-configmap.yaml"
echo ""

# Create ServiceMonitor for nginx-app metrics
cat <<EOF | kubectl apply -f -
apiVersion: monitoring.coreos.com/v1
kind: ServiceMonitor
metadata:
  name: nginx-app-metrics
  namespace: monitoring
  labels:
    app: nginx-app
spec:
  selector:
    matchLabels:
      app.kubernetes.io/name: nginx-app
  namespaceSelector:
    matchNames:
      - applications
  endpoints:
  - port: metrics
    interval: 15s
    path: /metrics
EOF

echo "ServiceMonitor created for nginx-app metrics"
