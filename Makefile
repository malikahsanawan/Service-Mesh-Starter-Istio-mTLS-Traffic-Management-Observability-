NAMESPACE ?= mesh-demo
ISTIO_PROFILE ?= demo
INGRESS_HOST ?= 0.0.0.0
INGRESS_PORT ?= 8080

.PHONY: init istio deploy istio-objects app port-forward destroy

init:
	@kubectl apply -f k8s/namespaces/mesh-demo-namespace.yaml

istio:
	@istioctl install -y --set profile=$(ISTIO_PROFILE)

deploy: app istio-objects

app:
	@kubectl apply -n $(NAMESPACE) -f k8s/app/deployment.yaml
	@kubectl apply -n $(NAMESPACE) -f k8s/app/service.yaml

istio-objects:
	@kubectl apply -n $(NAMESPACE) -f k8s/istio/peer-authentication.yaml
	@kubectl apply -n $(NAMESPACE) -f k8s/istio/destination-rule.yaml
	@kubectl apply -n $(NAMESPACE) -f k8s/istio/gateway.yaml
	@kubectl apply -n $(NAMESPACE) -f k8s/istio/virtual-service.yaml

port-forward:
	@echo "Forwarding ingressgateway to http://$(INGRESS_HOST):$(INGRESS_PORT)"
	@kubectl port-forward -n istio-system svc/istio-ingressgateway $(INGRESS_PORT):80

destroy:
	@kubectl delete -f k8s/istio --namespace $(NAMESPACE) --ignore-not-found
	@kubectl delete -f k8s/app --namespace $(NAMESPACE) --ignore-not-found
	@kubectl delete -f k8s/namespaces/mesh-demo-namespace.yaml --ignore-not-found

