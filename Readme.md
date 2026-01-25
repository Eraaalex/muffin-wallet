# ДЗ Prometheus: muffin-wallet (minikube)

## Запуск

```
minikube start
minikube addons enable ingress # чтобы работал ingress
minikube tunnel # чтобы работал ingress
```

### Запуск бд вне кластера из папки local-env

```bash
docker-compose up -d
```


### Prometheus Operator

```bash
helm repo add prometheus-community https://prometheus-community.github.io/helm-charts
helm repo update
kubectl create ns metrics
helm upgrade --install prom prometheus-community/kube-prometheus-stack \
  -n metrics \
  -f prom-values.yaml
  
#Проверка
kubectl get pods -n metrics
kubectl get crd
```

Открыть Prometheus через ingress:

```bash
cd ../ALL/charts
kubectl apply -f prom-ingress.yaml
kubectl get ingress -n metrics
```

### Развёртывание muffin-wallet (и muffin-currency) через helmfile

```bash
kubectl apply -f service-accounts.yaml
helmfile -f helmfile.yaml apply
# Проверки: 
kubectl get pods
kubectl get svc
kubectl get ingress
kubectl get deploy muffin-wallet -o wide
```

## PromQL-запросы

### Количество запросов в секунду по каждому методу REST API

```promql
sum by (method, uri) (
rate(http_server_requests_seconds_count{application="muffin-wallet", uri!~".*(actuator|swagger-ui).*"}[1m])
)
```

### Количество ошибок в логах приложения

```promql
sum(logback_events_total{application="muffin-wallet", level="error"})
```

Процент ошибок:
```
100 * (
sum(rate(http_server_requests_seconds_count{application="muffin-wallet",status=~"5..",uri!~".*(actuator|swagger).*"}[5m]))
/
sum(rate(http_server_requests_seconds_count{application="muffin-wallet",uri!~".*(actuator|swagger).*"}[5m]))
)
```


### 99-й персентиль времени ответа HTTP

```promql
histogram_quantile(0.99,
  sum by (le, method, uri) (rate(http_server_requests_seconds_bucket{application="muffin-wallet", uri!~".*(actuator|swagger).*"}[5m]))
)
```

Среднее время ответа: 

```
sum(rate(http_server_requests_seconds_sum{application="muffin-wallet",uri!~".*(actuator|swagger).*"}[5m]))
/
sum(rate(http_server_requests_seconds_count{application="muffin-wallet",uri!~".*(actuator|swagger).*"}[5m]))
```

### Количество активных соединений к PostgreSQL

```promql
sum(hikaricp_connections_active{application="muffin-wallet"})

sum by (pod) (hikaricp_connections_active{application="muffin-wallet"})
```

---

## 8) Проверка работоспособности и корректности изменения метрик

Сбор с 3 реплик

![img.png](img.png)

Изменение метрики RPS после вызовов GET метода

![img_1.png](img_1.png)

Инструкция: 

1) Поотправлять запросы с корректными данными
2) чтобы получить 5хх отправить запрос с некорректным типом на /muffin-wallet/transatrion с кошельком имеющим невекрный type.
3) Можно открыть http://muffin-wallet.com/actuator/prometheus и посмотреть что там изменились значения метрик
   http_server_requests_seconds_count, если отправляли ошибочные запросы то logback_events_total{application="muffin-wallet",level="error"} будет >=1.0
4) Еще вариант проверки отправить pql запросы выше по адресу http://prometheus.local/query


## Файлы

1) Для приложения

- service-accounts.yaml
- helmfile.yaml

Директории muffin-wallet/ и muffin-currency/

- templates/deployment.yaml
- templates/service.yaml
- templates/ingress.yaml
- templates/configmap*.yaml
- templates/servicemonitor.yaml
- values.yaml, Chart.yaml

4) Для Prometheus Operator

- prom-values.yaml
- prom-ingress.yaml