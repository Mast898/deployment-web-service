# deployment-web-service

создаем yaml файл Deploymenty, service с типом ExsteranName и http файл что будет отображать на странице

=============== Deployment.yaml ===============
команда: 
kubectl apply -f Deployment.yaml (создание statless приложения с 1 подом)

Просмотр Подов
просмотр kubectl get pods

----------------------------------------------------------------------------
Манифест statless-приложения

apiVersion: apps/v1
kind: Deployment # нужен для stateless приложений 
metadata: # как назовем add-web
  name: add-web
spec: # описание 
  replicas: 1 # сколько подов 
  selector: 
    matchLabels: # ключ значение, должен совподать с labels
      app: add-web 
  template:
    metadata:
      labels: # ключ значение, его же укажем в Service add-web. и должен совподать  matchLabels
        app: add-web
    spec: # описание 
      volumes: #  подключение тома, диск для передачи конфигурации. "Данные не хронит"
        - name: add-volum # имя такоеже прописываем в volumeMounts
          configMap: # тип диска 
             name: web-index 
      containers: # описание контейнера 
      - name: add-containers # имя контейнера 
        image: nginx # образ 
        resources: # какие ресурсы пропишем 
          limits: # тип лимита 
            memory: "128Mi" # оперативка 
            cpu: "500m" # ядро 
        volumeMounts: # это том, подключили к образу, нужен для сохраниния данных 
            - name: add-volum # имя должно совподать с volumes
              mountPath: /usr/share/nginx/html # по этому пути появиться файл index.html
        ports: # порт 
        - containerPort: 80 # стандартный 80 

=============== Service тип NodePort =============== 
команда:
kubectl apply -f Nodeport.yaml (создание сервиса)

просмотр: 
kubectl get service

----------------------------------------------------------------------------

apiVersion: v1 
kind: Service # тип Service
metadata: # указываю имя 
  name: add-nodeport
spec: # описание 
  type: NodePort # тип NodePort, его задача указать порт который я пропишу, или он сам автоматически окажет если не укажу какой хочу порт 
  selector: # ключ значение, имя должно быть совпадать с Deployment в labels
    app: add-web # имя такое же в Deployment
  ports: # порт 
  - port: 80 # стандартный порт 
    targetPort: 80 #стандартный порт 
    nodePort: 30010 # тут указываешь порт для доступа снаружи

=============== my-index.html ===============

Как выше сделаешь и создашь, примени команду на создания ConfigMap в configmap,ключ значение должен совпадать как в Deployment, в самом volumes там будет ConfigMap и то самое имя web-index которое я указал

команда:
kubectl create configmap web-index --from-file=index.html=my-index.html

проверь:
kubectl get configmap

зайди на Web-страницу и проверь, появились изменения или нет! Еще есть способ проверить войди в Pod и перейди по пути ниже !

команда:
kubectl exec -it имя пода -- sh путь до файл ls /usr/share/nginx/html в нем файл index.html

<!DOCTYPE html>
<html>
<head>
  <title>Мой кастомный сервис</title>
  <meta charset="utf-8">
  <style>
    body { font-family: sans-serif; text-align: center; margin-top: 100px; }
    h1 { color: #2c3e50; }
    .time { color: #e74c3c; font-weight: bold; }
  </style>
</head>
<body>
  <h1>🎉 Привет kubernetes!</h1>
  <p>Эта страница обновлена вручную через ConfigMap.</p>
  <p>Текущее время: <span id="clock" class="time">--:--:--</span></p>

  <script>
    function updateTime() {
      const now = new Date();
      document.getElementById('clock').textContent = now.toLocaleTimeString('ru-RU');
    }
    updateTime();
    setInterval(updateTime, 1000);
  </script>
</body>
</html>
Для подключения на web-сайт укажи ip кубера, посмотреть ip minikuber ip этот ip укажи http://ipкубера:порт что указал в Nodeport

=============== html-update.sh скрипт ===============
Этот скрипт нужен для обновления ConfigMap, если делаем изменения, нужно удалить ConfigMap, и создать заново, после проверяй страницу

#!/bin/bash
# Этот скрипт с указанием команды, для ускорение процесса 

echo "удаляю web-index"
kubectl delete configmap web-index

echo "создаю новый configmap web-index"
kubectl create configmap web-index --from-file=index.html=my-index.html

echo "мягкая перезагрузка: создаются новые Pod’ы, старые удаляются после готовности"
kubectl rollout restart deployment/add-web

echo "ждут готовности"
kubectl rollout status deployment/add-web