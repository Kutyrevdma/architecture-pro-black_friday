## Шаги для запуска и проверки

### 1. Перейдите в директорию проекта

```bash
cd task_3/mongo-sharding-repl
```

### 2. Запустите контейнеры

```bash
docker compose up -d
```

### 3. Инициализируйте шардирование

```bash
./init-repl.sh
```
* Дождитесь выполнение т.е. шага - Sharded cluster with replication initialized successfully!

### 4. Проверка

1. **Откройте приложение в браузере**  

Перейдите по адресу: http://localhost:8080

2. **Проверьте через curl**  
Выполните команду:
```bash
curl http://localhost:8080
```
Ожидаемый результат:

```json
{
  "mongo_topology_type": "Sharded",
  "mongo_replicaset_name": null,
  "mongo_db": "somedb",
  "read_preference": "Primary()",
  "mongo_nodes": [
    [
      "mongos",
      27017]
  ],
  "mongo_primary_host": null,
  "mongo_secondary_hosts": [],
  "mongo_is_primary": true,
  "mongo_is_mongos": true,
  "collections": {
    "helloDoc": {
      "documents_count": 1000
    }
  },
  "shards": {
    "shard1RS": "shard1RS/shard1-1:27018,shard1-2:27018,shard1-3:27018",
    "shard2RS": "shard2RS/shard2-1:27018,shard2-2:27018,shard2-3:27018"
  },
  "cache_enabled": false,
  "status": "OK"
}
```

