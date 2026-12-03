# truvami-shop-floor

![Version: 0.1.3](https://img.shields.io/badge/Version-0.1.3-informational?style=flat-square) ![Type: application](https://img.shields.io/badge/Type-application-informational?style=flat-square) ![AppVersion: v1.0.0](https://img.shields.io/badge/AppVersion-v1.0.0-informational?style=flat-square)

A Helm chart for truvami shop-floor - Next.js app for tracking bags and assets on the shop floor

## Values

| Key | Type | Default | Description |
|-----|------|---------|-------------|
| affinity | object | `{}` | Pod affinity rules. Empty: prefer spreading the replicas across nodes. |
| autoscaling.enabled | bool | `false` |  |
| autoscaling.maxReplicas | int | `6` |  |
| autoscaling.minReplicas | int | `2` |  |
| autoscaling.targetCPUUtilizationPercentage | int | `80` |  |
| cacheSizeLimit | string | `"256Mi"` | Size limit of the emptyDir at /app/.next/cache (optimized brand images and prerender data; the image cache is capped at 100 MB by the app) |
| config.apiUrl | string | `"http://truvami-api:8080"` | Truvami API base URL (TRUVAMI_API_URL). The app sends the user's Keycloak access token to it. Defaults to the in-cluster API service. |
| config.clientIp.header | string | `"cf-connecting-ip"` | Header that always carries the real client IP (AUTH_CLIENT_IP_HEADER). cf-connecting-ip is set by Cloudflare and can only be trusted while the ingress accepts traffic from Cloudflare alone. Without a CDN in front of ingress-nginx, use x-real-ip. |
| config.clientIp.trustedProxies | list | `[]` | IPs/CIDRs of the proxies that append X-Forwarded-For (AUTH_TRUSTED_PROXIES). Only used when header is empty. |
| config.keycloak.clientId | string | `"truvami-shop-floor"` | Confidential OIDC client (KEYCLOAK_CLIENT_ID). Its secret comes from secrets.keycloakClientSecret or existingSecret. |
| config.keycloak.issuer | string | `"https://sso.sbcdc.ch/auth/realms/truvami"` | Keycloak realm issuer (KEYCLOAK_ISSUER) |
| config.url | string | `""` | Public https origin of the app (BETTER_AUTH_URL). Keycloak redirects back to <url>/api/auth/callback/keycloak. Empty: https://<first ingress host>. |
| existingSecret | string | `""` | Name of an existing Secret holding BETTER_AUTH_SECRET and KEYCLOAK_CLIENT_SECRET. When set, the chart creates no Secret and ignores secrets.*. |
| existingSecretKeys.betterAuthSecret | string | `"BETTER_AUTH_SECRET"` | Key in existingSecret holding BETTER_AUTH_SECRET |
| existingSecretKeys.keycloakClientSecret | string | `"KEYCLOAK_CLIENT_SECRET"` | Key in existingSecret holding KEYCLOAK_CLIENT_SECRET |
| extraEnv | list | `[]` | Additional environment variables for the container |
| fullnameOverride | string | `""` |  |
| image.pullPolicy | string | `"Always"` | Image pull policy |
| image.repository | string | `"ghcr.io/truvami/shop-floor"` | Image repository. The image contains a customer's confidential floor plan: keep it in a private registry. |
| image.tag | string | `""` | Overrides the image tag whose default is the chart appVersion. |
| imagePullSecrets | list | `[]` | Pull secrets for the private image registry |
| ingress.annotations."nginx.ingress.kubernetes.io/proxy-body-size" | string | `"10m"` |  |
| ingress.annotations."nginx.ingress.kubernetes.io/proxy-buffer-size" | string | `"32k"` |  |
| ingress.className | string | `""` |  |
| ingress.enabled | bool | `false` |  |
| ingress.hosts[0].host | string | `"shop-floor.truvami.com"` |  |
| ingress.hosts[0].paths[0].path | string | `"/"` |  |
| ingress.hosts[0].paths[0].pathType | string | `"Prefix"` |  |
| ingress.tls | list | `[]` |  |
| livenessProbe.failureThreshold | int | `3` |  |
| livenessProbe.httpGet.path | string | `"/api/health"` |  |
| livenessProbe.httpGet.port | string | `"http"` |  |
| livenessProbe.periodSeconds | int | `10` |  |
| livenessProbe.timeoutSeconds | int | `3` |  |
| nameOverride | string | `""` |  |
| networkPolicy.apiPeers | list | `[{"podSelector":{"matchLabels":{"app.kubernetes.io/name":"truvami-api"}}}]` | Destinations allowed on the port of config.apiUrl, unless it is 443 (open to any destination). The port must also be the API container port, because NetworkPolicies see pod ports, not Service ports. Set to [] to allow any destination, or add a namespaceSelector if the API runs in another namespace. |
| networkPolicy.enabled | bool | `false` | Restrict traffic to the app port to the ingress controller and outbound traffic to DNS, HTTPS (Keycloak) and the Truvami API |
| networkPolicy.ingressPeers | list | `[{"namespaceSelector":{"matchLabels":{"kubernetes.io/metadata.name":"ingress-nginx"}}}]` | Sources allowed to reach the app port. Set to [] to allow any source. |
| nodeSelector | object | `{}` |  |
| pdb.enabled | bool | `true` |  |
| pdb.maxUnavailable | int | `1` |  |
| podAnnotations | object | `{}` |  |
| podLabels | object | `{}` |  |
| podSecurityContext.fsGroup | int | `65534` |  |
| preStopSleepSeconds | int | `5` | Seconds the pod keeps serving after it is marked for termination, so the ingress stops routing to it before Next.js receives SIGTERM |
| readinessProbe.failureThreshold | int | `3` |  |
| readinessProbe.httpGet.path | string | `"/api/health"` |  |
| readinessProbe.httpGet.port | string | `"http"` |  |
| readinessProbe.periodSeconds | int | `5` |  |
| readinessProbe.timeoutSeconds | int | `3` |  |
| replicaCount | int | `2` | Number of replicas. Sessions and OAuth state live in encrypted cookies, so replicas need no sticky sessions; they only have to share BETTER_AUTH_SECRET. |
| resources.limits.cpu | string | `"1000m"` |  |
| resources.limits.ephemeral-storage | string | `"1Gi"` |  |
| resources.limits.memory | string | `"768Mi"` |  |
| resources.requests.cpu | string | `"100m"` |  |
| resources.requests.ephemeral-storage | string | `"512Mi"` |  |
| resources.requests.memory | string | `"256Mi"` |  |
| secrets.betterAuthSecret | string | `""` | Encrypts the session and token cookies (BETTER_AUTH_SECRET); at least 32 characters: `openssl rand -base64 32`. Every replica must share it, so it is never generated by the chart. |
| secrets.keycloakClientSecret | string | `""` | Secret of the Keycloak client (KEYCLOAK_CLIENT_SECRET) |
| securityContext.allowPrivilegeEscalation | bool | `false` |  |
| securityContext.capabilities.drop[0] | string | `"ALL"` |  |
| securityContext.readOnlyRootFilesystem | bool | `true` |  |
| securityContext.runAsGroup | int | `65534` |  |
| securityContext.runAsNonRoot | bool | `true` |  |
| securityContext.runAsUser | int | `65534` |  |
| securityContext.seccompProfile.type | string | `"RuntimeDefault"` |  |
| service.port | int | `3000` | Service port (the container listens on 3000) |
| service.type | string | `"ClusterIP"` |  |
| serviceAccount.annotations | object | `{}` |  |
| serviceAccount.automount | bool | `false` | Mount the service account token. The app never calls the Kubernetes API. |
| serviceAccount.create | bool | `false` |  |
| serviceAccount.name | string | `""` |  |
| terminationGracePeriodSeconds | int | `30` | Grace period for in-flight requests on shutdown (includes preStopSleepSeconds) |
| tolerations | list | `[]` |  |
| volumeMounts | list | `[]` |  |
| volumes | list | `[]` |  |

----------------------------------------------
Autogenerated from chart metadata using [helm-docs v1.14.2](https://github.com/norwoodj/helm-docs/releases/v1.14.2)
