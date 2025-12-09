# Service Mesh Starter (Istio, mTLS, Traffic Management, Observability)

End-to-end Kubernetes setup that demonstrates Istio mTLS, ingress/egress traffic management, and hooks for Jaeger, Kiali, and Prometheus. Designed to be deployable to any CNCF-conformant cluster (Kind, K3d, GKE, EKS, AKS, etc.).

## Prerequisites
- Kubernetes cluster and `kubectl` configured
- `helm` and `istioctl` installed
- Ingress port access (e.g., via `kubectl port-forward` or a cloud LB)

## Quick start
```sh
make init          # create namespace + label for sidecar injection
make istio         # install Istio (demo profile)
make deploy        # deploy sample app + Istio traffic policies
make port-forward  # expose ingress locally (default 8080)
```
Then browse `http://localhost:8080/hello`.

## Project structure
- `Makefile` – convenience targets to install Istio, deploy workloads, and forward traffic
- `k8s/namespaces/` – namespace and sidecar injection labels
- `k8s/app/` – sample HTTP echo deployment + service
- `k8s/istio/` – mTLS, gateway, virtual service, and destination rule
- `k8s/observability/` – helm values to install Jaeger, Kiali, Prometheus/Grafana

## Install Istio
1) `make istio` (uses `istioctl install -y --set profile=demo`)
2) Confirm pods: `kubectl get pods -n istio-system`

## Deploy sample app
```sh
make init
make deploy
make port-forward   # forwards ingress to localhost:8080
curl -i http://localhost:8080/hello
```

## Traffic management & mTLS
- Namespace `mesh-demo` has `istio-injection=enabled`.
- `PeerAuthentication` sets STRICT mTLS in the namespace.
- `DestinationRule` enforces `ISTIO_MUTUAL` TLS and defines subset `v1`.
- `Gateway` + `VirtualService` route `/hello` from the ingress gateway to the service.

## Observability
- Istio demo profile ships with telemetry (Prometheus + Kiali + Jaeger) when installed with `istioctl install --set profile=demo`. If using a minimal/remote profile, install charts with:
  ```sh
  helm repo add jaegertracing https://jaegertracing.github.io/helm-charts
  helm upgrade --install jaeger jaegertracing/jaeger \
    -n observability --create-namespace -f k8s/observability/jaeger-values.yaml

  helm repo add kiali https://kiali.org/helm-charts
  helm upgrade --install kiali-server kiali/kiali-server \
    -n observability -f k8s/observability/kiali-values.yaml

  helm repo add prometheus-community https://prometheus-community.github.io/helm-charts
  helm upgrade --install kube-prometheus-stack prometheus-community/kube-prometheus-stack \
    -n observability -f k8s/observability/kps-values.yaml
  ```
- Access UIs (example port-forwards):
  ```sh
  kubectl port-forward -n istio-system svc/kiali 20001:20001
  kubectl port-forward -n istio-system svc/jaeger-query 16686:16686
  kubectl port-forward -n istio-system svc/prometheus 9090:9090
  ```

## Cleanup
```sh
make destroy
```

