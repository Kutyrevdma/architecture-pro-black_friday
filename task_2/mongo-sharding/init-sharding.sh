#!/bin/bash
set -e

echo "Initializing MongoDB sharded cluster"

docker compose exec -T configsvr mongosh --port 27019 --quiet <<EOF
rs.initiate({
  _id: "configRS",
  configsvr: true,
  members: [{ _id: 0, host: "configsvr:27019" }]
})
EOF

docker compose exec -T shard1 mongosh --port 27018 --quiet <<EOF
rs.initiate({
  _id: "shard1RS",
  members: [{ _id: 0, host: "shard1:27018" }]
})
EOF

docker compose exec -T shard2 mongosh --port 27020 --quiet <<EOF
rs.initiate({
  _id: "shard2RS",
  members: [{ _id: 0, host: "shard2:27020" }]
})
EOF

docker compose exec -T mongos mongosh --port 27017 --quiet <<EOF
sh.addShard("shard1RS/shard1:27018")
sh.addShard("shard2RS/shard2:27020")
EOF

docker compose exec -T mongos mongosh --port 27017 --quiet <<EOF
use somedb
sh.enableSharding("somedb")
db.createCollection("helloDoc")
sh.shardCollection("somedb.helloDoc", {"_id": "hashed"})
for (let i = 0; i < 1000; i++) { db.helloDoc.insertOne({ n: i, msg: "Hello from shard " + i }) }
EOF

echo "Sharded cluster initialized successfully!"
