# Q14 · Export cert-manager information

## How do we distinguish a type from an instance?

Use *kubectl get crd* to list definitions. Use *kubectl explain* to document the nested field. Shell redirection saves exactly the text that the command prints.

ACME challenges and orders belong to a related group. Check the exported rows and file sizes. Shell redirection can create an empty file even when a command fails.

## Check the installation

Identify all three Deployments. Each must have the desired ready replica count. Confirm the Certificate resource belongs to cert-manager.io.

```bash
kubectl -n cert-manager get deployments
kubectl api-resources --api-group=cert-manager.io
kubectl get crd
```

## Preserve the original table format

Keep the header and match both API suffixes. Filtering complete default rows preserves the columns. The API version on explain chooses the correct Certificate type.

```bash
kubectl get crd | awk \
  'NR==1 || $1 ~ /^[^.]+\.(acme\.)?cert-manager\.io$/' \
  > ~/resources.yaml
kubectl explain certificate.spec.subject \
  --api-version=cert-manager.io/v1 > ~/subject.yaml
```

## Inspect the contents of both files

Expect the original header and six definitions in this pinned installation. The other file must describe subject and its nested attributes. Compare its complete contents with a fresh query.

```bash
cat ~/resources.yaml
head -n 18 ~/subject.yaml
kubectl explain certificate.spec.subject \
  --api-version=cert-manager.io/v1 | diff - ~/subject.yaml
```

## Grade your attempt

The checker compares both files with fresh kubectl output, including the header and the ACME group. All three components must be ready.

```bash
bash q14 check
```

## References

- [Reference 1](https://cert-manager.io/docs/reference/api-docs/)
- [Reference 2](https://kubernetes.io/docs/reference/kubectl/generated/kubectl_explain/)
