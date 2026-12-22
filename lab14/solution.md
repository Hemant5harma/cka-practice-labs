# Q14 · Prepare a cert-manager handover

## How do we distinguish a type from an instance?

Use *kubectl get crd* to list definitions. Use *kubectl explain* to document the nested field. Shell redirection saves exactly the text that the command prints.

Ask whether get certificates would work. Explain that ACME challenges and orders belong to a related API group. Compare the six rows with what is registered. An empty file can exist after an unsuccessful redirected command.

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
  > lab14/definitions.txt
kubectl explain certificate.spec.subject \
  --api-version=cert-manager.io/v1 > lab14/subject.txt
```

## Inspect the contents of both files

Expect the original header and six definitions in this pinned installation. The other file must describe subject and its nested attributes. Compare its complete contents with a fresh query.

```bash
cat lab14/definitions.txt
head -n 18 lab14/subject.txt
kubectl explain certificate.spec.subject \
  --api-version=cert-manager.io/v1 | diff - lab14/subject.txt
```

## Grade your attempt

The checker compares both files with fresh kubectl output, including the header and the ACME group. All three components must be ready.

```bash
bash answer.sh 14

# Exit 0 means all checks passed.
# On failure, inspect the reported condition.
```

## References

- [Reference 1](https://cert-manager.io/docs/reference/api-docs/)
- [Reference 2](https://kubernetes.io/docs/reference/kubectl/generated/kubectl_explain/)
