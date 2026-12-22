# Q10 · Deploy Argo CD with existing CRDs

## How do we keep rendering and installation consistent?

A CRD registers an API type. A chart may put CRDs in templates. Its own value *crds.install=false* prevents this version of the chart from rendering those definitions.

Differentiate chart version from application version. Show why Helm’s generic CRD flag alone is insufficient here. Avoid showing generated Secret contents. Treat this pinned release as an isolated training example.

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
opts=(--version 7.7.3 --namespace bridge
      --set crds.install=false)
helm template captain argo/argo-cd "${opts[@]}" \
  > lab10/rendered.yaml
wc -l lab10/rendered.yaml
grep -c '^kind: CustomResourceDefinition' lab10/rendered.yaml

helm install captain argo/argo-cd "${opts[@]}"
```

## Compare release and file

Look for captain, deployed and argo-cd-7.7.3. Confirm Helm saved the disable setting and its manifest also contains zero CRDs. Check readiness separately.

```bash
helm list -n bridge
helm get values captain -n bridge
helm get manifest captain -n bridge \
  | grep -c '^kind: CustomResourceDefinition'
kubectl -n bridge get pods
```

## Grade your attempt

The checker compares the file and release inventories, verifies the chart and its values, checks the three existing CRDs and requires a ready server.

```bash
bash answer.sh 10

# Exit 0 means all checks passed.
# On failure, inspect the reported condition.
```

## References

- [Reference 1](https://raw.githubusercontent.com/argoproj/argo-helm/argo-cd-7.7.3/charts/argo-cd/values.yaml)
- [Reference 2](https://helm.sh/docs/helm/helm_template/)
