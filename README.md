# HW

## Конфигурация Istio (что сделано и чем)

### Ingress Gateway
- **Внешний доступ к muffin-wallet через Istio IngressGateway** реализован манифестом: `istio-gateway-muffin-wallet.yaml`  
  (Gateway слушает входящий трафик).
- **Маршрутизация по хосту `muffin-wallet.com`** реализована манифестом: `istio-vs-muffin-wallet-ingress.yaml`  
  (VirtualService: `Host: muffin-wallet.com` - сервис `muffin-wallet`).

### Observability
- **Установка Prometheus / Kiali / Jaeger** выполнена через Istio addons:
    - `samples/addons/prometheus.yaml`
    - `samples/addons/kiali.yaml`
    - `samples/addons/jaeger.yaml`
- **Сбор метрик** обеспечивается Envoy sidecar (`istio-proxy`) + Prometheus addon (скрейпит метрики прокси).
- **Трассировка (distributed tracing) между сервисами** включена манифестом: `telemetry.yaml`  
  (Telemetry включает tracing и sampling, трейсы в Jaeger).

### VirtualService / ServiceEntry / Gateway
- **Маршрутизация между muffin-wallet и muffin-currency внутри mesh** реализована манифестом: `istio-vs-muffin-currency.yaml`.
- **Доступ к внешней PostgreSQL (docker-compose) через Istio** реализован:
    - `istio-se-postgres.yaml` — ServiceEntry (разрешает egress к внешней БД)

### Деплой сервисов
- **muffin-wallet и muffin-currency разворачиваются через helmfile**: `helmfile.yaml`.

# Muffin wallet

## Database structure

![ER](https://www.plantuml.com/plantuml/svg/5Smx4W8X303GtbFe0IHZQxLNYIG8Co7iv2FNLwlNlSC3BNBAvJQqIX9VUyJfJm33NTuZUhxIsUhIO8rIrmGar8Ui3yniRUXzemW763U7paWE4uS2hGfivVpl1olz_080)

## Sequence Diagram

![SD](https://www.plantuml.com/plantuml/svg/5Sqn4W8X30NGtbFe0IHZQxLNYV0HPa9OIU9UNxTwvTlCUNaCkTowPec2QtFVxKcq-4ZlxYrUOLXvgaCzvJc82-j3vfT6rDhrVh08d1QgKGCNey5TgSnCXaz0Cz9-7Xkq_Fq1)