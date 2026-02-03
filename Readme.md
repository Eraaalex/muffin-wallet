# ДЗ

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


### 
Запуск приложений в папке ALL
```
helmfile sync
```
Запуск графаны, зипкина и локи

```
helm repo add grafana https://grafana.github.io/helm-charts
helm repo update

helm upgrade --install loki grafana/loki -n metrics -f observability/loki-values.yaml
helm upgrade --install promtail grafana/promtail -n metrics -f observability/promtail-values.yaml

kubectl apply -f observability/zipkin.yaml
```

Ингрессы: 

```
kubectl apply -f observability/loki-ingress.yaml
kubectl apply -f observability/grafana-ingress.yaml

```

---

## Проверка работоспособности

Инструкция: 

1) Поотправлять запросы с корректными данными
2) чтобы получить 5хх отправить запрос с некорректным типом на /muffin-wallet/transatrion с кошельком имеющим невекрный type.
3) Можно открыть http://loki.local/loki/api/v1/label/traceId/values и посмотреть что там теперь есть значения трейсов
3) Можно открыть http://loki.local/loki/api/v1/label/logLevel/values и посмотреть что там теперь есть значения уровней лога
4) Еще в локи можно глянуть что то типо http://loki.local/loki/api/v1/query_range?query=%7Bfilename%3D~%22%2Fvar%2Flog%2Fpods%2Fdefault_muffin-wallet.*%22%7D&limit=4999
- это покажет собираемые логи
5) В графане открываем http://grafana.local/ логинимся, и либо сами вбиваем просто в дашборд 
`{namespace="default", logLevel="ERROR", traceId="<можно взять из http://loki.local/loki/api/v1/label/traceId/values>"}`
Либо втавляем дашборд из файла `ALL/observability/grafana-log-dashboard.json`

6) Для трейсов открываем http://zipkin.local и можно по такому же traceId из локи найти трейс, в случае транзакционного запроса
будет отображен вызов muffin-currency
   
### Файлы

в папке ALL/observability

так же 
