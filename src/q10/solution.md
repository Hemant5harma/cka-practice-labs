# Q10 · Deploy Argo CD with existing CRDs

## How do we keep rendering and installation consistent?

A CRD registers an API type. A chart may put CRDs in templates. Its own value *crds.install=false* prevents this version of the chart from rendering those definitions.

Pin the chart version and use the chart’s own CRD switch. Keep the rendered manifest private because it can include Secrets.

## Find the versioned CRD switch

Inspect the already registered API types. Confirm the options in this specific chart version before using them.

```bash
helm repo add argo https://argoproj.github.io/argo-helm
kubectl get crd | grep argoproj.io
helm show values argo/argo-cd --version 7.7.3 \
  | grep -A 5 '^crds:'
```

## Reuse one array of options

Confirm the rendered file is nonempty. Expect zero CRD definitions. A zero-match grep prints 0 with exit status 1. Inspect unexpected results before running install.

```bash
opts=(--version 7.7.3 --namespace argocd
      --set crds.install=false)
helm template argocd argo/argo-cd "${opts[@]}" \
  > ~/argo-helm.yaml
wc -l ~/argo-helm.yaml
grep -c '^kind: CustomResourceDefinition' ~/argo-helm.yaml

helm install argocd argo/argo-cd "${opts[@]}"
```

## Compare release and file

Look for argocd, deployed and argo-cd-7.7.3. Confirm Helm saved the disable setting and its manifest also contains zero CRDs. Check readiness separately.

```bash
helm list -n argocd
helm get values argocd -n argocd
helm get manifest argocd -n argocd \
  | grep -c '^kind: CustomResourceDefinition'
kubectl -n argocd get pods
```

## Grade your attempt

The checker compares the file and release inventories, verifies the chart and its values, checks the three existing CRDs and requires a ready server.

```bash
bash q10 check
```

## References

- [Reference 1](https://raw.githubusercontent.com/argoproj/argo-helm/argo-cd-7.7.3/charts/argo-cd/values.yaml)
- [Reference 2](https://helm.sh/docs/helm/helm_template/)
