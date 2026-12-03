# truvami-website

![Version: 0.1.0](https://img.shields.io/badge/Version-0.1.0-informational?style=flat-square) ![Type: application](https://img.shields.io/badge/Type-application-informational?style=flat-square) ![AppVersion: 008ba31413f5d88f99924e0db1f5f28ecf2c7ae3](https://img.shields.io/badge/AppVersion-008ba31413f5d88f99924e0db1f5f28ecf2c7ae3-informational?style=flat-square)

A Helm chart for the services behind the static truvami.com website (lead form service)

## Values

| Key | Type | Default | Description |
|-----|------|---------|-------------|
| fullnameOverride | string | `""` |  |
| imagePullSecrets | list | `[]` | Pull secrets for the private truvami/website images on ghcr.io |
| leads.affinity | object | `{}` |  |
| leads.config.allowedOrigins | list | `[]` | Origins that may post the form (ALLOWED_ORIGINS), exact scheme and host. Empty: siteUrl and its www form. List the test address here while the site runs on one. |
| leads.config.pipedrive.domain | string | `""` | Pipedrive subdomain (PIPEDRIVE_DOMAIN), e.g. "truvami". Empty: api.pipedrive.com |
| leads.config.pipedrive.ownerId | string | `""` | Id of the Pipedrive user that owns new leads (PIPEDRIVE_OWNER_ID) |
| leads.config.siteUrl | string | `"https://truvami.com"` | The website (SITE_URL). Thank-you redirects go here; with allowedOrigins empty, it and its www form are the only origins that may post. |
| leads.config.trustedProxies | int | `2` | Reverse proxies in front that append X-Forwarded-For (TRUSTED_PROXIES). The rate limit counts the address the outermost of them saw: 2 = Cloudflare in front of ingress-nginx, 1 = ingress-nginx alone, 0 = none. |
| leads.enabled | bool | `true` | Deploy the lead service |
| leads.existingSecret | string | `""` | Name of an existing Secret holding the keys below. When set, the chart creates no Secret and ignores leads.secrets. |
| leads.existingSecretKeys.pipedriveApiToken | string | `"PIPEDRIVE_API_TOKEN"` | Key in existingSecret holding PIPEDRIVE_API_TOKEN (required) |
| leads.existingSecretKeys.turnstileSecretKey | string | `"TURNSTILE_SECRET_KEY"` | Key in existingSecret holding TURNSTILE_SECRET_KEY (optional) |
| leads.extraEnv | list | `[]` | Additional environment variables for the container |
| leads.image.pullPolicy | string | `"Always"` | Image pull policy |
| leads.image.repository | string | `"ghcr.io/truvami/website-leads"` | Image repository |
| leads.image.tag | string | `""` | Overrides the image tag (a truvami/website commit SHA) whose default is the chart appVersion. |
| leads.ingress.annotations | object | `{}` |  |
| leads.ingress.className | string | `""` |  |
| leads.ingress.enabled | bool | `false` |  |
| leads.ingress.hosts[0].host | string | `"api.truvami.com"` |  |
| leads.ingress.hosts[0].paths[0].path | string | `"/website"` |  |
| leads.ingress.hosts[0].paths[0].pathType | string | `"Prefix"` |  |
| leads.ingress.tls | list | `[]` |  |
| leads.livenessProbe.httpGet.path | string | `"/health"` |  |
| leads.livenessProbe.httpGet.port | string | `"http"` |  |
| leads.livenessProbe.periodSeconds | int | `10` |  |
| leads.livenessProbe.timeoutSeconds | int | `3` |  |
| leads.networkPolicy.enabled | bool | `false` | Restrict traffic to the service port to the ingress controller and outbound traffic to DNS and HTTPS (Pipedrive, Cloudflare Turnstile) |
| leads.networkPolicy.ingressPeers | list | `[{"namespaceSelector":{"matchLabels":{"kubernetes.io/metadata.name":"ingress-nginx"}}}]` | Sources allowed to reach the service port. Set to [] to allow any source. |
| leads.nodeSelector | object | `{}` |  |
| leads.pdb.enabled | bool | `false` |  |
| leads.pdb.minAvailable | int | `1` |  |
| leads.podAnnotations | object | `{}` |  |
| leads.podLabels | object | `{}` |  |
| leads.podSecurityContext | object | `{}` |  |
| leads.readinessProbe.httpGet.path | string | `"/health"` |  |
| leads.readinessProbe.httpGet.port | string | `"http"` |  |
| leads.readinessProbe.periodSeconds | int | `5` |  |
| leads.readinessProbe.timeoutSeconds | int | `3` |  |
| leads.replicaCount | int | `1` | Number of replicas. The rate limit is kept per process, so each replica allows a visitor its own quota. |
| leads.resources.limits.cpu | string | `"200m"` |  |
| leads.resources.limits.ephemeral-storage | string | `"256Mi"` |  |
| leads.resources.limits.memory | string | `"192Mi"` |  |
| leads.resources.requests.cpu | string | `"50m"` |  |
| leads.resources.requests.ephemeral-storage | string | `"128Mi"` |  |
| leads.resources.requests.memory | string | `"96Mi"` |  |
| leads.secrets.pipedriveApiToken | string | `""` | Pipedrive API token (PIPEDRIVE_API_TOKEN) of a user that may create persons, organizations and leads. Required: without it the pod does not start (the service would answer 503 to every lead). |
| leads.secrets.turnstileSecretKey | string | `""` | Cloudflare Turnstile secret (TURNSTILE_SECRET_KEY). Optional. Set it only together with the site key in the website build (PUBLIC_TURNSTILE_SITE_KEY): with it, every request without a captcha token is refused. |
| leads.securityContext.allowPrivilegeEscalation | bool | `false` |  |
| leads.securityContext.capabilities.drop[0] | string | `"ALL"` |  |
| leads.securityContext.readOnlyRootFilesystem | bool | `true` |  |
| leads.securityContext.runAsGroup | int | `65534` |  |
| leads.securityContext.runAsNonRoot | bool | `true` |  |
| leads.securityContext.runAsUser | int | `65534` |  |
| leads.securityContext.seccompProfile.type | string | `"RuntimeDefault"` |  |
| leads.service.port | int | `8787` | Service port (the container listens on 8787) |
| leads.service.type | string | `"ClusterIP"` |  |
| leads.tolerations | list | `[]` |  |
| leads.volumeMounts | list | `[]` |  |
| leads.volumes | list | `[]` |  |
| nameOverride | string | `""` |  |
| serviceAccount.annotations | object | `{}` |  |
| serviceAccount.automount | bool | `false` | Mount the service account token. The services never call the Kubernetes API. |
| serviceAccount.create | bool | `false` |  |
| serviceAccount.name | string | `""` |  |

----------------------------------------------
Autogenerated from chart metadata using [helm-docs v1.14.2](https://github.com/norwoodj/helm-docs/releases/v1.14.2)
