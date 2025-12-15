# Grafana Dashboard Setup Guide

## Overview
This directory contains monitoring configurations for visualizing pod availability and chaos engineering events.

## Components

### 1. Prometheus
- Collects metrics from Kubernetes and applications
- Scrapes metrics every 15 seconds
- Retains data for 7 days
- Storage: 50Gi persistent volume

### 2. Grafana
- Visualizes metrics from Prometheus
- Pre-configured dashboards
- Storage: 10Gi persistent volume
- Default credentials: admin / (see installation output)

### 3. Key Metrics

#### Pod Availability Metrics
```promql
# Pod availability percentage
(sum(kube_pod_status_phase{namespace="applications", pod=~"nginx-app.*", phase="Running"}) / sum(kube_pod_status_phase{namespace="applications", pod=~"nginx-app.*"})) * 100

# Ready pods percentage
(sum(kube_pod_status_ready{namespace="applications", pod=~"nginx-app.*", condition="true"}) / sum(kube_pod_status_ready{namespace="applications", pod=~"nginx-app.*"})) * 100

# Unhealthy pods
sum(kube_pod_status_phase{namespace="applications", pod=~"nginx-app.*", phase!="Running"})

# Pod restart rate
sum(rate(kube_pod_container_status_restarts_total{namespace="applications", pod=~"nginx-app.*"}[5m])) * 300
```

#### Chaos Event Metrics
```promql
# Active chaos experiments
sum(chaos_mesh_experiments{namespace="chaos-mesh"})

# Chaos experiment changes
changes(chaos_mesh_experiments{namespace="chaos-mesh"}[5m])

# Failed chaos experiments
sum(chaos_mesh_experiments{namespace="chaos-mesh", phase="Failed"})
```

#### Application Metrics
```promql
# Request rate
sum(rate(nginx_http_requests_total{namespace="applications"}[2m]))

# Response time (p50, p95, p99)
histogram_quantile(0.95, rate(nginx_http_request_duration_seconds_bucket{namespace="applications"}[5m]))

# Error rate
sum(rate(nginx_http_requests_total{namespace="applications", status=~"5.."}[2m]))
```

#### Resource Metrics
```promql
# CPU usage by pod
sum(rate(container_cpu_usage_seconds_total{namespace="applications", pod=~"nginx-app.*", container!=""}[5m])) by (pod)

# Memory usage by pod
sum(container_memory_working_set_bytes{namespace="applications", pod=~"nginx-app.*", container!=""}) by (pod)
```

## Installation

### Install Monitoring Stack
```bash
chmod +x monitoring/install-monitoring.sh
./monitoring/install-monitoring.sh
```

### Import Custom Dashboard

#### Method 1: Via ConfigMap
```bash
# The dashboard is automatically imported via ConfigMap
kubectl apply -f monitoring/grafana-configmap.yaml
```

#### Method 2: Via Grafana UI
1. Access Grafana dashboard (see installation output for URL)
2. Navigate to **Dashboards** → **Import**
3. Upload `monitoring/grafana-dashboard.json`
4. Select Prometheus datasource
5. Click **Import**

#### Method 3: Via API
```bash
GRAFANA_URL="http://YOUR_GRAFANA_IP"
GRAFANA_USER="admin"
GRAFANA_PASSWORD="admin123"

curl -X POST \
  -H "Content-Type: application/json" \
  -d @monitoring/grafana-dashboard.json \
  http://${GRAFANA_USER}:${GRAFANA_PASSWORD}@${GRAFANA_URL}/api/dashboards/db
```

## Dashboard Panels

### 1. Pod Availability vs Chaos Events
- **Type**: Time series graph
- **Metrics**: 
  - Pod availability percentage
  - Ready pods percentage
- **Annotations**: Chaos events marked in red
- **Purpose**: Visualize correlation between chaos events and availability

### 2. Running Pods
- **Type**: Gauge
- **Metric**: Count of running pods
- **Thresholds**: Green (>5), Yellow (3-5), Red (<3)

### 3. Unhealthy Pods
- **Type**: Stat
- **Metric**: Count of non-running pods
- **Purpose**: Quick alert on unhealthy state

### 4. Pod Restart Rate
- **Type**: Bar chart
- **Metric**: Restart rate over 5-minute windows
- **Purpose**: Track recovery patterns

### 5. Nginx Request Rate
- **Type**: Time series
- **Metric**: Requests per second
- **Purpose**: Monitor application load

### 6. Response Time Percentiles
- **Type**: Time series
- **Metrics**: p50, p95, p99 latencies
- **Purpose**: Track performance degradation

### 7. CPU Usage by Pod
- **Type**: Time series
- **Metric**: CPU usage per pod
- **Purpose**: Resource utilization monitoring

### 8. Memory Usage by Pod
- **Type**: Time series
- **Metric**: Memory usage per pod
- **Purpose**: Memory pressure detection

## Chaos Event Annotations

Chaos events are automatically annotated on the dashboard using:

```json
{
  "datasource": "Prometheus",
  "enable": true,
  "expr": "changes(chaos_mesh_experiments{namespace=\"chaos-mesh\"}[5m]) > 0",
  "iconColor": "red",
  "name": "Chaos Events",
  "titleFormat": "Chaos Engineering Event"
}
```

This marks vertical red lines on graphs when chaos experiments start/stop.

## Query Examples

### Availability During Chaos
```promql
# Average availability during chaos events
avg_over_time(
  (sum(kube_pod_status_phase{namespace="applications", pod=~"nginx-app.*", phase="Running"}) 
  / sum(kube_pod_status_phase{namespace="applications", pod=~"nginx-app.*"})) * 100
  [5m]
)
```

### Recovery Time
```promql
# Time to recover to full availability after chaos
time() - 
  max(timestamp(
    (sum(kube_pod_status_phase{namespace="applications", pod=~"nginx-app.*", phase="Running"}) 
    / sum(kube_pod_status_phase{namespace="applications", pod=~"nginx-app.*"})) < 1
  ))
```

### Self-Healing Effectiveness
```promql
# Percentage of time system is fully available
avg_over_time(
  (sum(kube_pod_status_phase{namespace="applications", pod=~"nginx-app.*", phase="Running"}) 
  >= bool 3) [1h]
) * 100
```

## Alerting Rules

Create PrometheusRules for alerting:

```yaml
apiVersion: monitoring.coreos.com/v1
kind: PrometheusRule
metadata:
  name: nginx-app-alerts
  namespace: monitoring
spec:
  groups:
  - name: nginx-app
    interval: 30s
    rules:
    - alert: LowPodAvailability
      expr: |
        (sum(kube_pod_status_phase{namespace="applications", pod=~"nginx-app.*", phase="Running"}) 
        / sum(kube_pod_status_phase{namespace="applications", pod=~"nginx-app.*"})) * 100 < 60
      for: 2m
      labels:
        severity: warning
      annotations:
        summary: "Low pod availability for nginx-app"
        description: "Only {{ $value }}% of nginx-app pods are running"
    
    - alert: HighRestartRate
      expr: |
        sum(rate(kube_pod_container_status_restarts_total{namespace="applications", pod=~"nginx-app.*"}[5m])) * 300 > 5
      for: 5m
      labels:
        severity: warning
      annotations:
        summary: "High pod restart rate"
        description: "nginx-app pods are restarting frequently"
```

## Access Grafana

### Via LoadBalancer
```bash
# Get Grafana IP
kubectl get svc prometheus-grafana -n monitoring

# Access at: http://<EXTERNAL-IP>
```

### Via Port Forward
```bash
kubectl port-forward -n monitoring svc/prometheus-grafana 3000:80

# Access at: http://localhost:3000
```

### Via Ingress (Production)
```yaml
apiVersion: networking.k8s.io/v1
kind: Ingress
metadata:
  name: grafana
  namespace: monitoring
spec:
  ingressClassName: nginx
  rules:
  - host: grafana.example.com
    http:
      paths:
      - path: /
        pathType: Prefix
        backend:
          service:
            name: prometheus-grafana
            port:
              number: 80
```

## Troubleshooting

### No Data in Dashboard
1. Check Prometheus targets:
   ```bash
   kubectl port-forward -n monitoring svc/prometheus-kube-prometheus-prometheus 9090:9090
   # Visit http://localhost:9090/targets
   ```

2. Verify ServiceMonitor:
   ```bash
   kubectl get servicemonitor -n monitoring
   kubectl describe servicemonitor nginx-app-metrics -n monitoring
   ```

3. Check metrics endpoint:
   ```bash
   kubectl port-forward -n applications svc/nginx-app-metrics 9113:9113
   curl http://localhost:9113/metrics
   ```

### Chaos Events Not Showing
1. Verify chaos experiments are running:
   ```bash
   kubectl get podchaos,networkchaos,stresschaos -n chaos-mesh
   ```

2. Check Chaos Mesh metrics:
   ```bash
   kubectl port-forward -n chaos-mesh svc/chaos-dashboard 2333:2333
   # Visit http://localhost:2333
   ```

### Dashboard Not Loading
1. Check Grafana logs:
   ```bash
   kubectl logs -n monitoring deployment/prometheus-grafana
   ```

2. Verify datasource connection:
   - Go to Configuration → Data Sources
   - Test Prometheus connection

## Performance Tuning

### Prometheus
```yaml
# Adjust retention and storage
prometheus:
  prometheusSpec:
    retention: 15d
    retentionSize: "100GB"
    storageSpec:
      volumeClaimTemplate:
        spec:
          resources:
            requests:
              storage: 200Gi
```

### Grafana
```yaml
# Enable caching and optimize queries
grafana:
  grafana.ini:
    dataproxy:
      timeout: 300
    database:
      cache_mode: shared
```

## Best Practices

1. **Dashboard Organization**
   - Group related metrics
   - Use consistent time ranges
   - Enable auto-refresh (10s-30s)

2. **Query Optimization**
   - Use recording rules for complex queries
   - Limit cardinality with label selectors
   - Use appropriate time ranges

3. **Alerting**
   - Set appropriate thresholds
   - Use `for:` clause to avoid flapping
   - Include actionable information in annotations

4. **Security**
   - Change default Grafana password
   - Enable HTTPS with TLS certificates
   - Use RBAC for access control
   - Enable audit logging
