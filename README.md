# deployment-web-service

создаем yaml файл Deploymenty, service с типом ExsteranName и http файл что будет отображать на странице

# команда: 
kubectl apply -f Deployment.yaml (создание statless приложения с 1 подом)

# команда просмотр Подов
kubectl get pods

----------------------------------------------------------------------------

=============== my-index.html ===============

Как выше сделаешь и создашь, примени команду на создания ConfigMap сам configmap это ключ значение он должен совпадать как в Deployment, в самом volumes там будет ConfigMap и то самое имя web-index которое я указал

команда:
kubectl create configmap web-index --from-file=index.html=my-index.html

проверь:
kubectl get configmap

зайди на Web-страницу и проверь, появились изменения или нет!
Есть еще способ проверить html, войди в Pod и перейди по пути ниже !

команда:
kubectl exec -it имя пода -- sh путь до файл ls /usr/share/nginx/html в нем файл index.html


Для подключения на web-сайт укажи ip кубера, 
посмотреть ip пропиши  minikuber ip
этот ip укажи http://ipкубера:порт что указал в Nodeport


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