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